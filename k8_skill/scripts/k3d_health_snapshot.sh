#!/usr/bin/env bash
# Read-only health snapshot helper for a k3d cluster.
# Usage: ./k3d_health_snapshot.sh <cluster-name>
# Strictly read-only: performs no mutations to clusters or kubeconfig.

set -euo pipefail

CLUSTER="${1:-}"

if ! command -v k3d >/dev/null 2>&1 || ! command -v kubectl >/dev/null 2>&1; then
  echo "ERROR: Both 'k3d' and 'kubectl' must be installed and in PATH." >&2
  exit 1
fi

if [[ -z "$CLUSTER" ]]; then
  echo "=== K3D CLUSTERS ==="
  k3d cluster list
  exit 0
fi

CTX="k3d-${CLUSTER}"

echo "=== CLUSTER: ${CLUSTER} (context: ${CTX}) ==="
echo "--- NODES ---"
kubectl --context "${CTX}" get nodes -o wide

echo ""
echo "--- NON-RUNNING / UNHEALTHY PODS ---"
kubectl --context "${CTX}" get pods -A --field-selector=status.phase!=Running,status.phase!=Succeeded -o wide || true

echo ""
echo "--- POD SUMMARY BY NAMESPACE ---"
kubectl --context "${CTX}" get pods -A --no-headers | awk '{print $1, $4}' | sort | uniq -c

echo ""
echo "--- DEPLOYMENTS ---"
kubectl --context "${CTX}" get deployments -A -o wide

echo ""
echo "--- RECENT WARNING EVENTS (LAST 15) ---"
kubectl --context "${CTX}" get events -A --field-selector=type=Warning --sort-by='.lastTimestamp' | tail -n 15 || true
