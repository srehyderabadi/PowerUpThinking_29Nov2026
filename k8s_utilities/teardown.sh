#!/usr/bin/env bash
set -euo pipefail

for name in demo1 demo2; do
  if k3d cluster list -o json | grep -q "\"name\":\"${name}\""; then
    echo "Deleting k3d cluster '${name}'..."
    k3d cluster delete "${name}"
  else
    echo "Cluster '${name}' not found, skipping."
  fi
done

echo "Teardown complete."
