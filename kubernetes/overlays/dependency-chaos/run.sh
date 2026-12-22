#!/usr/bin/env bash
# Runs one transfer journey in the cluster while Speedscale answers for the compliance provider.
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")" && pwd)
scenario=${1:-}
[[ -f "$root/replays/$scenario.yaml" ]] || {
  echo "Usage: run.sh healthy|http-500|no-response|slow-4s" >&2
  exit 2
}
: "${KUBE_CONTEXT:?Set KUBE_CONTEXT to your development cluster}"
kube=(kubectl --context "$KUBE_CONTEXT" -n banking-chaos)
out=${RESULTS:-$root/results}/$scenario
compliance=up
min_seconds=0
fresh=false
# What the service must log about the provider, so a fault that never landed fails the run.
expected='status=200'
case "$scenario" in
  http-500) compliance=down expected='status=500' ;;
  no-response) compliance=down expected='HttpTimeoutException' ;;
  slow-4s) min_seconds=4 ;;
esac

if ! "${kube[@]}" get trafficreplay "compliance-$scenario" >/dev/null 2>&1; then
  for old in $("${kube[@]}" get trafficreplay -o name | grep /compliance- || true); do
    "${kube[@]}" delete "$old" --wait --timeout=120s
  done
  "${kube[@]}" apply -f "$root/replays/$scenario.yaml"
  fresh=true
fi
for _ in {1..60}; do
  [[ $("${kube[@]}" get trafficreplay "compliance-$scenario" -o json | jq -r '.status.initializedTime // empty') ]] && break
  sleep 2
done
"${kube[@]}" rollout status deployment/banking-transactions --timeout=180s
# A Terminating pod can still take a request, so wait until the redirected pod is the only one.
for _ in {1..60}; do
  "${kube[@]}" get pods -l app=banking-transactions -o json | jq -e '
    (.items | length) == 1 and any(.items[0].spec.hostAliases[]?.hostnames[]; . == "api.complyadvantage.com")' >/dev/null && break
  sleep 1
done
"${kube[@]}" get trafficreplay

mkdir -p "$out"
if $fresh; then
  # The first request into a restarted JVM is slow. Keep it out of the measured run.
  echo "Warming up the restarted service..."
  for _ in 1 2 3 4; do
    "${kube[@]}" exec deploy/playwright -- env COMPLIANCE="$compliance" MIN_SECONDS="$min_seconds" npx playwright test >"$out/warm-up.log" 2>&1 || true
    [[ $("${kube[@]}" logs deploy/banking-transactions -c transactions-service | grep -c 'Fraud check for') -ge 2 ]] && break
  done
fi
since=$(date -u +%Y-%m-%dT%H:%M:%SZ)
status=0
"${kube[@]}" exec deploy/playwright -- env COMPLIANCE="$compliance" MIN_SECONDS="$min_seconds" npx playwright test 2>&1 | tee "$out/journey.log" || status=$?
echo
"${kube[@]}" logs deploy/banking-transactions -c transactions-service --since-time="$since" |
  grep -E 'Fraud check for|Transfer compliance response|^(java|Caused by).*(ompliance|HttpTimeout|EOF|closed|reset)|Transfer completed' |
  sed -E 's/^.{10} ([0-9:.]+) \[[^]]+\] INFO +\[,\] [a-z.]+\.([A-Z])/\1 \2/' | tee "$out/transactions.log"
"${kube[@]}" get pods >"$out/pods.txt"
"${kube[@]}" get trafficreplay "compliance-$scenario" -o json >"$out/replay.json"
pod=$("${kube[@]}" get pods -l app=playwright -o jsonpath='{.items[0].metadata.name}')
"${kube[@]}" cp "$pod:/work/results" "$out/playwright" >/dev/null 2>&1
grep -q "$expected" "$out/transactions.log" || {
  echo "FAILED: the service log does not show $expected from the provider." >&2
  status=1
}
echo "Evidence: $out"
exit "$status"
