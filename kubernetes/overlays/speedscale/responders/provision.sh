#!/usr/bin/env bash
set -euo pipefail

if (( $# < 3 || $# > 4 )); then
  printf 'Usage: %s {--check|bundle-directory} tenant config-file [context]\n' "$0" >&2
  exit 2
fi

bundle=$1
tenant=$2
config=$3
context=${4:-}
responders=$(cd -- "$(dirname -- "$0")" && pwd)
test_config=banking-mock-fail-closed

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

cloud() {
  local args=(--config "$config")
  if [[ -n $context ]]; then
    args+=(--context "$context")
  fi
  speedctl "${args[@]}" "$@"
}

command -v jq >/dev/null || fail 'Install jq before running this command.'
command -v speedctl >/dev/null || fail 'Install speedctl before running this command.'
[[ -r $config ]] || fail "Cannot read the speedctl config: $config"
actual=$(cloud get tenant | jq -er '.name')
[[ $actual == "$tenant" ]] || fail "Expected tenant $tenant, but speedctl is connected to $actual."

if [[ $bundle != --check ]]; then
  scratch=$(mktemp -d)
  trap 'rm -rf -- "$scratch"' EXIT
  install -m 600 "$config" "$scratch/$(basename -- "$config")"
  config="$scratch/$(basename -- "$config")"
  export SPEEDSCALE_HOME="$scratch"
  mkdir -p "$scratch/data/snapshots"
  for manifest in "$responders"/replay-banking-*.yaml; do
    id=$(awk '$1 == "snapshotID:" {print $2}' "$manifest")
    jq -e --arg id "$id" '.id == $id' "$bundle/snapshots/$id.json" >/dev/null ||
      fail "The bundle is missing valid metadata for snapshot $id."
    [[ -s $bundle/snapshots/$id/raw.jsonl ]] || fail "The bundle is missing traffic for snapshot $id."
    cp "$bundle/snapshots/$id.json" "$scratch/data/snapshots/"
    mkdir -p "$scratch/data/snapshots/$id"
    cp "$bundle/snapshots/$id/raw.jsonl" "$scratch/data/snapshots/$id/"
  done
fi

if ! saved_config=$(cloud get test-config "$test_config" 2>&1); then
  [[ $saved_config == *NotFound* && $bundle != --check ]] || fail "$saved_config"
  cloud put test-config "$responders/$test_config.json"
  saved_config=$(cloud get test-config "$test_config")
fi
jq -e '.cluster.replayMode == "responder-only" and .cluster.sidecarTlsOut != true and .responder.passthroughMode != true' \
  <<< "$saved_config" >/dev/null || fail "The test config $test_config differs from the eBPF overlay config."

for manifest in "$responders"/replay-banking-*.yaml; do
  id=$(awk '$1 == "snapshotID:" {print $2}' "$manifest")
  if ! snapshot=$(cloud get snapshot "$id" 2>&1); then
    [[ $snapshot == *NotFound* && $bundle != --check ]] || fail "$id: $snapshot"
    cloud push snapshot "$id"
    snapshot=$(cloud get snapshot "$id")
  fi
  if [[ $bundle != --check ]] && jq -e '.status == "In Progress"' <<< "$snapshot" >/dev/null; then
    cloud wait snapshot "$id" --timeout 5m >/dev/null
    snapshot=$(cloud get snapshot "$id")
  fi
  jq -e '.status == "Complete" and (.recordsProcessed | tonumber) > 0' \
    <<< "$snapshot" >/dev/null || fail "Snapshot $id is not ready. Check its analysis status in Speedscale."
  printf '%s ready\n' "$id"
done

printf 'Banking responder assets are ready in tenant %s.\n' "$tenant"
