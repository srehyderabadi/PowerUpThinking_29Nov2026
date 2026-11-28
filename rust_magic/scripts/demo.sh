#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAVA_DIR="${ROOT_DIR}/java-app"
K8S_DIR="${ROOT_DIR}/k8s"
LOADTEST_JS="${ROOT_DIR}/loadtest/loadtest.js"
RESULTS_DIR="${ROOT_DIR}/results"
JAVA_RESULTS="${RESULTS_DIR}/java_latest.txt"
RUST_RESULTS="${RESULTS_DIR}/rust_latest.txt"

ensure_cargo_path() {
  export PATH="$HOME/.cargo/bin:$PATH"
}

deploy_java() {
  echo "🚀 Building Java Spring Boot image..."
  docker build -t rust-magic-java:1.0.0 "${JAVA_DIR}"
  echo "📦 Importing into k3d-demo1..."
  k3d image import rust-magic-java:1.0.0 -c demo1
  echo "☸️  Deploying to k3d-demo1 (namespace: rust-magic)..."
  kubectl --context k3d-demo1 apply -f "${K8S_DIR}/namespace.yaml"
  kubectl --context k3d-demo1 apply -f "${K8S_DIR}/java-deployment.yaml"
  kubectl --context k3d-demo1 rollout status deployment/rust-magic-java -n rust-magic --timeout=90s
  echo "🌐 Smoke test via Traefik Ingress (http://localhost:18080/health):"
  curl -sS http://localhost:18080/health && echo ""
}

loadtest_java() {
  mkdir -p "${RESULTS_DIR}"
  echo "🔥 Running k6 load test against Java (k3d-demo1 @ http://localhost:18080)..."
  {
    echo "=== Java Load Test ($(date '+%Y-%m-%d %H:%M:%S')) ==="
    TARGET_URL="http://localhost:18080" k6 run --summary-export="${RESULTS_DIR}/java_summary.json" "${LOADTEST_JS}"
    echo ""
    echo "📊 Java Pod Resource Usage (k3d-demo1):"
    kubectl --context k3d-demo1 top pod -n rust-magic
    echo ""
    echo "💾 Java Image Size:"
    docker images rust-magic-java:1.0.0
  } | tee "${JAVA_RESULTS}"
  echo "💾 Saved Java results to ${JAVA_RESULTS}"
}

convert_rust() {
  ensure_cargo_path
  if ! command -v rust-anything >/dev/null 2>&1; then
    echo "❌ rust-anything not found. See INSTALLATION.md."
    exit 1
  fi
  cd "${JAVA_DIR}"
  mkdir -p rust
  echo "🦀 Analyzing Java codebase with rust-anything..."
  rust-anything analyze . -o rust/plan.md --whole-app
  echo "☕ Building Java JAR for behavioral recording..."
  mvn package -DskipTests -B
  echo "🎥 Recording Java HTTP behavior on 127.0.0.1:8080..."
  rust-anything app record . --http http://127.0.0.1:8080 -- \
    java -XX:-UsePerfData -jar target/rust-magic-java-1.0.0.jar
  echo "🚪 Scaffolding Rust front-door..."
  rust-anything app front-door .
  echo "ℹ️  Next: port units to Rust (via agent + rust-anything skill), then run:"
  echo "   cd ${JAVA_DIR} && rust-anything app replay . && rust-anything gate rust/app && rust-anything app lift ."
}

deploy_rust() {
  if [ ! -d "${JAVA_DIR}/rust/app" ]; then
    echo "❌ ${JAVA_DIR}/rust/app not found. Run convert-rust (and lift) first."
    exit 1
  fi
  echo "🦀 Building Rust image..."
  docker build -f "${K8S_DIR}/rust.Dockerfile" -t rust-magic-rust:1.0.0 "${JAVA_DIR}/rust/app"
  echo "📦 Importing into k3d-demo2..."
  k3d image import rust-magic-rust:1.0.0 -c demo2
  echo "☸️  Deploying to k3d-demo2 (namespace: rust-magic)..."
  kubectl --context k3d-demo2 apply -f "${K8S_DIR}/namespace.yaml"
  kubectl --context k3d-demo2 apply -f "${K8S_DIR}/rust-deployment.yaml"
  kubectl --context k3d-demo2 rollout status deployment/rust-magic-rust -n rust-magic --timeout=60s
  echo "🌐 Smoke test via Traefik Ingress (http://localhost:18081/health):"
  curl -sS http://localhost:18081/health && echo ""
}

loadtest_rust() {
  mkdir -p "${RESULTS_DIR}"
  echo "⚡ Running k6 load test against Rust (k3d-demo2 @ http://localhost:18081)..."
  {
    echo "=== Rust Load Test ($(date '+%Y-%m-%d %H:%M:%S')) ==="
    TARGET_URL="http://localhost:18081" k6 run --summary-export="${RESULTS_DIR}/rust_summary.json" "${LOADTEST_JS}"
    echo ""
    echo "📊 Rust Pod Resource Usage (k3d-demo2):"
    kubectl --context k3d-demo2 top pod -n rust-magic
    echo ""
    echo "💾 Rust Image Size:"
    docker images rust-magic-rust:1.0.0
  } | tee "${RUST_RESULTS}"
  echo "💾 Saved Rust results to ${RUST_RESULTS}"
}

compare() {
  if [ "${1:-}" = "--fresh" ] || [ ! -f "${JAVA_RESULTS}" ] || [ ! -f "${RUST_RESULTS}" ]; then
    loadtest_java
    echo ""
    loadtest_rust
  else
    echo "📂 Using saved results (pass --fresh to re-run both load tests):"
    cat "${JAVA_RESULTS}"
    echo ""
    cat "${RUST_RESULTS}"
  fi
}

reset_demo() {
  echo "🧹 Cleaning up Kubernetes namespaces, Docker images, and generated artifacts..."
  kubectl --context k3d-demo1 delete namespace rust-magic --ignore-not-found
  kubectl --context k3d-demo2 delete namespace rust-magic --ignore-not-found
  docker rmi -f rust-magic-java:1.0.0 rust-magic-rust:1.0.0 2>/dev/null || true
  rm -rf "${JAVA_DIR}/rust" "${JAVA_DIR}/target" "${RESULTS_DIR}"
  echo "✅ Reset complete."
}

usage() {
  cat <<EOF
Usage: $(basename "$0") <action>

Actions:
  deploy-java     Build, import, and deploy Java Spring Boot to k3d-demo1
  loadtest-java   Run k6 load test and check pod memory on k3d-demo1
  convert-rust    Analyze, record, and scaffold Rust conversion via rust-anything
  deploy-rust     Build, import, and deploy Rust app to k3d-demo2
  loadtest-rust   Run k6 load test and check pod memory on k3d-demo2
  compare         Run k6 + pod memory + image size comparison across demo1 & demo2
  reset           Delete rust-magic namespaces, images, and generated artifacts
EOF
}

if [ $# -eq 0 ]; then
  echo "=== Rust Magic Demo Menu ==="
  PS3="Choose an action (1-8): "
  options=("deploy-java" "loadtest-java" "convert-rust" "deploy-rust" "loadtest-rust" "compare" "reset" "quit")
  select opt in "${options[@]}"; do
    case "$opt" in
      quit) exit 0 ;;
      "") echo "Invalid option." ;;
      *) "${0}" "$opt"; break ;;
    esac
  done
  exit 0
fi

case "$1" in
  deploy-java) deploy_java ;;
  loadtest-java) loadtest_java ;;
  convert-rust) convert_rust ;;
  deploy-rust) deploy_rust ;;
  loadtest-rust) loadtest_rust ;;
  compare) compare "${2:-}" ;;
  reset) reset_demo ;;
  -h|--help) usage ;;
  *) echo "Unknown action: $1"; usage; exit 1 ;;
esac
