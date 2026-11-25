#!/usr/bin/env bash
# Runs user-service against a mocked Postgres, replays the recording, then lets an ephyra
# property test find a bug. Needs docker, cargo and proxymock. No database or network at run time.
set -uo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
SVC="$HERE/../../backend/user-service"
PROXYMOCK="${PROXYMOCK:-$HOME/.speedscale/proxymock}"
[ -x "$PROXYMOCK" ] || PROXYMOCK="$(command -v proxymock)"
IMAGE=dd-demo-user-service
APP=dd-demo-app
APP_PORT=18080
DB_MOCK_PORT=65432
RECORDING=proxymock/recorded-datadog-demo
REGRESSIONS=proxymock/regressions-ephyra
LOG_DIR="$HERE/logs"
JWT_SECRET="${JWT_SECRET:-banking-app-super-secret-key-change-this-in-production-256-bit}"

mkdir -p "$LOG_DIR"
cd "$SVC" || exit 1

step() { printf '\n\033[1m== %s\033[0m\n' "$*"; }

MOCK_PID=""
stop_all() {
  docker rm -f "$APP" >/dev/null 2>&1
  [ -n "$MOCK_PID" ] && kill "$MOCK_PID" 2>/dev/null && wait "$MOCK_PID" 2>/dev/null
  MOCK_PID=""
}
trap stop_all EXIT

# A fresh mock per step: Postgres mock responses are served in recorded order.
start_stack() {
  stop_all
  "$PROXYMOCK" mock --in "$RECORDING" --map "$DB_MOCK_PORT=postgres://localhost:56432" \
    --no-passthrough >"$LOG_DIR/mock.log" 2>&1 &
  MOCK_PID=$!
  sleep 4
  docker run -d --name "$APP" -p "$APP_PORT:8080" \
    -e DB_HOST=host.docker.internal -e DB_PORT="$DB_MOCK_PORT" -e DB_NAME=banking_app \
    -e DB_USERNAME=user_service_user -e DB_PASSWORD=user_service_pass -e DB_SCHEMA=user_service \
    -e JWT_SECRET="$JWT_SECRET" -e SIM_USER_COUNT=20 "$IMAGE" >/dev/null
  for _ in $(seq 60); do
    curl -s -o /dev/null "http://localhost:$APP_PORT/health" && return 0
    sleep 1
  done
  echo "user-service did not become healthy" >&2
  docker logs "$APP" | tail -20 >&2
  exit 1
}

replay() {
  "$PROXYMOCK" replay --in "$1" --fail-if "requests.response-match-pct<100" --test-against "http://localhost:$APP_PORT" 2>&1 | tee "$LOG_DIR/replay.log" | tail -12
  return "${PIPESTATUS[0]}"
}

step "Build the service image if missing"
docker image inspect "$IMAGE" >/dev/null 2>&1 || docker build -q -t "$IMAGE" .

step "1. Start user-service with Postgres fully mocked from the recording"
rm -rf "$REGRESSIONS"
start_stack
echo "user-service is healthy on :$APP_PORT with no database"

step "2. Replay the recorded traffic"
replay "$RECORDING" && echo "REPLAY PASSED" || echo "REPLAY FAILED (unexpected)"

step "3. ephyra property test: a recorded user logs in only with the exact registered password"
start_stack
(cd "$HERE/property-tests" && SUT_URL="http://localhost:$APP_PORT" cargo test --test login -- --nocapture 2>&1 \
  | grep -E "shrunk password|regression RRPair|FAILED|panicked|counterexample|shrinking|reproduce|test result")
echo "(failure above is the finding)"

step "4. Replay the regression RRPair the property test wrote (recorded 401, expect a mismatch)"
start_stack
if replay "$REGRESSIONS"; then
  echo "REGRESSION PASSED (bug fixed)"
elif grep -qE "failed to initialize|no test or mock files found" "$LOG_DIR/replay.log"; then
  echo "REGRESSION RRPAIR REJECTED (demo error)" >&2
  exit 1
else
  echo "REGRESSION FAILED as expected: recorded 401, service returned 200"
fi
