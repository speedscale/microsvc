#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd -- "$(dirname -- "$0")/fixtures"

for service in accounts transactions fraud notification user ai; do
  # Format the hash of the sorted fixture checksums as a custom UUID (version 8).
  hash=$(shasum -a 256 "$service"/*.md "$service.json" | shasum -a 256)
  id="${hash:0:8}-${hash:8:4}-8${hash:13:3}-8${hash:17:3}-${hash:20:12}"
  cat <<EOF
---
apiVersion: speedscale.com/v1
kind: TrafficReplay
metadata:
  namespace: banking-app
  name: replay-banking-$service
spec:
  snapshotID: $id
  testConfigID: banking-synthetic-v1
EOF
done
