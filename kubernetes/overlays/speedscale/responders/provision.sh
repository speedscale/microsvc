#!/usr/bin/env bash
set -euo pipefail

if (( $# < 3 || $# > 4 )); then
  printf 'Usage: %s {--demo|--check-demo|--check|bundle-directory} tenant config-file [context]\n' "$0" >&2
  exit 2
fi

mode=$1
check=false
synthetic=false
case "$mode" in
  --demo) synthetic=true ;;
  --check-demo) synthetic=true; check=true ;;
  --check) check=true ;;
  --*) printf 'Unknown option: %s\n' "$mode" >&2; exit 2 ;;
  *) bundle=$mode ;;
esac
tenant=$2
config=$3
context=${4:-}
responders=$(cd -- "$(dirname -- "$0")" && pwd)
test_config=banking-mock-fail-closed
config_file="$responders/$test_config.json"
manifests=("$responders"/replay-banking-*.yaml)
demo="$responders/../../speedscale-demo"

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

if $synthetic || ! $check; then
  scratch=$(mktemp -d)
  trap 'rm -rf -- "$scratch"' EXIT
  # speedctl resolves data/snapshots relative to the config directory.
  tenant_config="$scratch/tenant.yaml"
  if [[ $config == *.json ]]; then tenant_config="$scratch/tenant.json"; fi
  install -m 600 "$config" "$tenant_config"
  config=$tenant_config
  export SPEEDSCALE_HOME="$scratch"
  mkdir -p "$scratch/data/snapshots"
fi

if $synthetic; then
  command -v proxymock >/dev/null || fail 'Install proxymock before running this command.'
  manifests=("$demo/snapshots.yaml")
  "$demo/snapshot-ids.sh" | diff -u "$demo/snapshots.yaml" - || fail "Demo snapshot IDs are out of date."
  # Push the RRPairs with explicit responder rules, including on a first upload.
  while read -r service id; do
    target="$scratch/data/snapshots/$id"
    mkdir "$target"
    # speedctl rewrites its local metadata during upload. Keep the original for verification.
    cp "$demo/fixtures/$service.json" "$scratch/$id.json"
    jq --arg id "$id" '.id = $id | .status = "Complete"' "$scratch/$id.json" > "$target.json"
    SPEEDCTL_CONFIG="$config" SPEEDCTL_CONTEXT="$context" "$demo/read-fixtures.sh" "$service" > "$target/raw.jsonl"
    files=("$demo/fixtures/$service/"*.md)
    jq -se --arg service "banking-$service" --argjson count "${#files[@]}" '
      length == $count and all(.[]; .service == $service and .direction == "OUT" and .isTls)
    ' "$target/raw.jsonl" >/dev/null || fail "Invalid demo traffic for $service."
  done < <(awk '$1 == "name:" {sub(/^replay-banking-/, "", $2); service=$2}
                $1 == "snapshotID:" {print service, $2}' "$demo/snapshots.yaml")
  test_config=$(awk '$1 == "testConfigID:" {print $2; exit}' "$demo/snapshots.yaml")
  jq --arg id "$test_config" '.id = $id' "$config_file" > "$scratch/demo.json"
  config_file="$scratch/demo.json"
elif ! $check; then
  for manifest in "${manifests[@]}"; do
    id=$(awk '$1 == "snapshotID:" {print $2}' "$manifest")
    jq -e --arg id "$id" '.id == $id' "$bundle/snapshots/$id.json" >/dev/null ||
      fail "The bundle is missing valid metadata for snapshot $id."
    [[ -s $bundle/snapshots/$id/raw.jsonl ]] || fail "The bundle is missing traffic for snapshot $id."
    cp "$bundle/snapshots/$id.json" "$scratch/data/snapshots/"
    mkdir -p "$scratch/data/snapshots/$id"
    cp "$bundle/snapshots/$id/raw.jsonl" "$scratch/data/snapshots/$id/"
  done
fi

ids=$(awk '$1 == "snapshotID:" {print $2}' "${manifests[@]}")
[[ $(sort -u <<< "$ids" | wc -l) -eq 6 ]] || fail "Expected six unique banking snapshots."

if ! saved_config=$(cloud get test-config "$test_config" 2>&1); then
  [[ $saved_config == *NotFound* && $check == false ]] || fail "$saved_config"
  cloud put test-config "$config_file"
  saved_config=$(cloud get test-config "$test_config")
fi
jq -e '.cluster.replayMode == "responder-only" and .cluster.sidecarTlsOut != true and .responder.passthroughMode != true' \
  <<< "$saved_config" >/dev/null || fail "The test config $test_config differs from the eBPF overlay config."

if $synthetic; then
  jq -e --slurpfile expected "$config_file" '. == $expected[0]' <<< "$saved_config" >/dev/null ||
    fail "The existing $test_config config does not match the demo. No config was overwritten."
fi

# Submit all six before waiting so the tenant can analyze them concurrently.
if ! $check; then
  for id in $ids; do
    if ! snapshot=$(cloud get snapshot "$id" 2>&1); then
      [[ $snapshot == *NotFound* ]] || fail "$id: $snapshot"
      cloud push snapshot "$id" </dev/null
    fi
  done
fi

for id in $ids; do
  snapshot=$(cloud get snapshot "$id")
  if ! $check && jq -e '.status == "In Progress"' <<< "$snapshot" >/dev/null; then
    cloud wait snapshot "$id" --timeout 5m >/dev/null || fail "Analysis failed or timed out for snapshot $id."
    snapshot=$(cloud get snapshot "$id")
  fi
  jq -e '.status == "Complete" and (.recordsProcessed | tonumber) > 0' \
    <<< "$snapshot" >/dev/null || fail "Snapshot $id is not ready. Check its analysis status in Speedscale."
  if $synthetic; then
    jq -e --arg id "$id" --slurpfile pairs "$scratch/data/snapshots/$id/raw.jsonl" --slurpfile meta "$scratch/$id.json" '
      .id == $id and .meta.name == $meta[0].meta.name and
      (.recordsProcessed | tonumber) == ($pairs | length) and
      ([.tokenizerConfig.responder[]? | del(.id, .tags)] == $meta[0].tokenizerConfig.responder) and
      ([.outTraffic[] | select(.tls and .port == 443) | range(.numRequests) as $i | .hostname] | sort)
        == ([$pairs[].http.req.host] | sort)
    ' <<< "$snapshot" >/dev/null || fail "Snapshot $id does not match the expected demo traffic."
  fi
  printf '%s ready\n' "$id"
done

printf 'Banking responder assets are ready in tenant %s.\n' "$tenant"
