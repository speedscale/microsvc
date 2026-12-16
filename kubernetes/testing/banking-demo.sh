#!/usr/bin/env bash
set -euo pipefail

if (( $# != 1 )); then
  echo "Usage: $0 kubernetes-context" >&2
  exit 2
fi
testing=$(cd -- "$(dirname -- "$0")" && pwd)
demo="$testing/../overlays/speedscale-demo"
k=(kubectl --context "$1" -n banking-app)

services=(accounts transactions fraud notification user ai)
for service in "${services[@]}"; do
  replay="replay-banking-$service"
  id=$(awk -v name="$replay" '$1 == "name:" {found = $2 == name} found && $1 == "snapshotID:" {print $2}' "$demo/snapshots.yaml")
  "${k[@]}" get trafficreplay "$replay" -o json |
    jq -e --arg id "$id" '.spec.mode == "responder-only" and .spec.snapshotID == $id
      and .spec.testConfigID == "banking-synthetic-v1"' >/dev/null || {
        echo "Unexpected replay configuration for $replay" >&2
        exit 1
      }
  "${k[@]}" wait --for=condition=MocksReady "trafficreplay/$replay" --timeout=8m
  "${k[@]}" wait --for=condition=Running "trafficreplay/$replay" --timeout=8m
done

responders='{}'
for service in "${services[@]}"; do
  app="banking-$service"
  "${k[@]}" rollout status "deployment/$app" --timeout=5m
  ip=$("${k[@]}" get deployment "$app" -o json |
    jq -er --arg replay "replay-$app" 'select(.metadata.labels["replay.speedscale.com/env-id"] == $replay)
      | .metadata.annotations["replay.speedscale.com/responder-ip"] | select(length > 0)')
  "${k[@]}" get services -l "app=responder,replay.speedscale.com/env-id=replay-$app" -o json |
    jq -e --arg ip "$ip" 'any(.items[]; .spec.clusterIP == $ip)' >/dev/null
  "${k[@]}" get pods -l "app=$app" -o json | jq -e '
    [.items[] | select(.metadata.deletionTimestamp == null)] |
    length > 0 and all(.[]; any(.status.initContainerStatuses[]?;
      .name == "speedscale-initproxy-responder" and .state.terminated.exitCode == 0))' >/dev/null
  responders=$(jq -c --arg service "$service" --arg ip "$ip" '.[$service] = $ip' <<< "$responders")
done

"${k[@]}" rollout status deployment/banking-gateway --timeout=5m
"${k[@]}" rollout status deployment/banking-frontend --timeout=5m
fixtures=$("$demo/read-fixtures.sh" "${services[@]}" | jq -cs 'map({service, compressed: .tags.compressed, http})')
"${k[@]}" exec -i deployment/banking-ai -c ai-service -- python -u - "$fixtures" "$responders" < "$testing/banking-demo.py"
