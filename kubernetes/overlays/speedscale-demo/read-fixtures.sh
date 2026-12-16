#!/usr/bin/env bash
set -euo pipefail

# proxymock converts files in place. Only copy the Markdown covered by the snapshot ID.
fixtures=$(cd -- "$(dirname -- "$0")/fixtures" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
for service in "$@"; do
  mkdir "$scratch/$service"
  cp "$fixtures/$service/"*.md "$scratch/$service/"
done
proxymock --no-cert-install --config "${SPEEDCTL_CONFIG:?Set SPEEDCTL_CONFIG}" \
  ${SPEEDCTL_CONTEXT:+--context "$SPEEDCTL_CONTEXT"} files convert --in "$scratch" --out-format json >&2
# Remove temporary paths and let the cloud analyzer compute signatures with the snapshot rules.
jq -c 'del(.tags.file, .signature)' "$scratch"/*/*.json
