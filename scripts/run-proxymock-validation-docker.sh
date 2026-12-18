#!/usr/bin/env bash
# Run the same proxymock validation as CI inside Docker so host port 5432 can stay in use
# (proxymock binds its Postgres mock on 127.0.0.1:5432 inside the container).
#
# Requires Docker. Pass PROXYMOCK_API_KEY when proxymock is not yet initialized.
# If the key is unset and proxymock is uninitialized, run-proxymock-validation.sh exits 0 (skip).
#
# Usage:
#   ./scripts/run-proxymock-validation-docker.sh
#   PROXYMOCK_API_KEY=... ./scripts/run-proxymock-validation-docker.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$SCRIPT_DIR")"

exec docker run --rm \
  -e PROXYMOCK_API_KEY \
  -e PROXYMOCK_APP_URL \
  -e HOME=/root \
  -v "${ROOT}:/work" \
  -w /work \
  mcr.microsoft.com/dotnet/sdk:8.0 \
  bash -lc 'set -euo pipefail
    apt-get update -qq && apt-get install -y -qq curl ca-certificates >/dev/null
    curl -Lfs https://downloads.speedscale.com/proxymock/install-proxymock | sh
    export PATH="$HOME/.speedscale:$PATH"
    ./scripts/run-proxymock-validation.sh'
