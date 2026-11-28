#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

for cmd in docker k3d kubectl kubectx kubens; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required tool: $cmd"
    exit 1
  fi
done

create_cluster() {
  local name="$1"
  local lb_port="$2"
  if k3d cluster list -o json | grep -q "\"name\":\"${name}\""; then
    echo "Cluster '${name}' already exists, skipping creation."
  else
    echo "Creating k3d cluster '${name}' (Traefik LB -> localhost:${lb_port})..."
    k3d cluster create "${name}" -p "${lb_port}:80@loadbalancer" --wait
  fi
}

create_cluster "demo1" "18080"
create_cluster "demo2" "18081"

echo "Applying manifests to k3d-demo1..."
kubectl --context k3d-demo1 apply -f "${SCRIPT_DIR}/manifests/demo1.yaml"

echo "Applying manifests to k3d-demo2..."
kubectl --context k3d-demo2 apply -f "${SCRIPT_DIR}/manifests/demo2.yaml"

echo ""
echo "Setup complete! Available contexts:"
kubectx | grep -E "demo1|demo2" || kubectx
echo ""
echo "Next: install krew plugins if not already installed:"
echo "  brew install krew"
echo "  export PATH=\"\${KREW_ROOT:-\$HOME/.krew}/bin:\$PATH\""
echo "  kubectl krew install view-secret tree neat"
