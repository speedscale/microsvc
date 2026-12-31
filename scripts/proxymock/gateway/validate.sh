#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
cd "$here/../../.."
base=$(git rev-parse --verify --end-of-options "${1:?Supply the base commit}^{commit}")
work=$(mktemp -d)
work=$(cd "$work" && pwd)
trap 'rm -rf "$work"' EXIT

# Both builds use the base wrapper and the same test inputs.
service=backend/api-gateway
mkdir "$work/base" "$work/change"
git archive "$base" "$service"/{.mvn,mvnw,pom.xml,src} | tar -x -C "$work/base"
cp -R "$work/base/$service/"{.mvn,mvnw} "$service/"{pom.xml,src} "$work/change/"
python3 "$here/expand.py" "$work/sample"
# Only the combined verdict belongs in the Actions summary.
replay=(env -u GITHUB_STEP_SUMMARY "$here/../replay-service.sh" api-gateway --compare-status)

echo "Replaying 3,218 requests against base $base"
"${replay[@]}" "$work/base/$service" "$work/sample" "$work/before"
echo "Replaying the same requests against the working tree"
rc=0
"${replay[@]}" "$work/change" "$work/sample" "$work/after" "$work/before/replayed" || rc=$?
if [[ $rc != 0 && $rc != 3 ]]; then
  echo "Candidate replay failed to complete (exit $rc)" >&2
  exit 1
fi
summary="$work/summary.txt"
status=0
python3 "$here/check.py" "$work/before/replayed" "$work/after/replayed" "$rc" > "$summary" || status=$?
cat "$summary"
if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  sed 's/^/    /' "$summary" >> "$GITHUB_STEP_SUMMARY"
fi
exit "$status"
