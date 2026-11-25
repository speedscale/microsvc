#!/usr/bin/env bash
# Optional control for run-demo.sh: the login property with and without seeds from the recording,
# 200 tests per run, a freshly reset mock for every arm and seed.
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
    --no-passthrough >"$LOG_DIR/control-mock.log" 2>&1 &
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

SEEDS="${SEEDS:-1 2 3 4 5}"
docker image inspect "$IMAGE" >/dev/null 2>&1 || docker build -q -t "$IMAGE" .
(cd "$HERE/property-tests" && cargo test --test control --no-run -q 2>&1 | tail -3)
for seed in $SEEDS; do
  for arm in seeded unseeded_any_char unseeded_alphanumeric; do
    start_stack
    (cd "$HERE/property-tests" && EPHYRA_SEED="$seed" SUT_URL="http://localhost:$APP_PORT" \
      cargo test --test control "$arm" -- --exact --nocapture 2>&1 | grep -E "^RESULT|panicked at src")
  done
done
