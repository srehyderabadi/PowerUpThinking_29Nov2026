<div align="center">

<img src="./assets/powerup-thinking-29nov2026.jpg" alt="SREHyderabadi Special Session — Power Up Thinking (29 Nov 2026)" width="520" />

# ⚡ PowerUpThinking — 29 Nov 2026 Live Demo

**Work smarter. Automate the toil. Make AI your operational co-pilot.**  
*A curated session by [SREHyderabadi](https://github.com/srehyderabadi) — from Shell Productivity & AI-Powered Kubernetes Diagnostics to Zero-Overhead Rust Microservices.*

[![LinkedIn Post](https://img.shields.io/badge/LinkedIn-Session%20Announcement-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/feed/update/urn:li:activity:7532434434193747968)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-k3d-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](./k8s_utilities/DEMO_GUIDE.md)
[![Rust](https://img.shields.io/badge/Rust-Axum%20%2B%20Tokio-000000?style=for-the-badge&logo=rust&logoColor=white)](./rust_magic/DEMO_GUIDE.md)
[![Java](https://img.shields.io/badge/Java-Spring%20Boot%2021-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)](./rust_magic/java-app)
[![k6](https://img.shields.io/badge/Load%20Test-Grafana%20k6-7D64FF?style=for-the-badge&logo=k6&logoColor=white)](./rust_magic/loadtest/loadtest.js)
[![AI Skills](https://img.shields.io/badge/AI%20Agent-Skills-10B981?style=for-the-badge)](#-whats-inside)

<br/>

<a href="https://www.linkedin.com/feed/update/urn:li:activity:7532434434193747968">
  <img src="./assets/linkedin-cta.svg" alt="LinkedIn Session Announcement — Like and Share!" width="720" />
</a>

</div>

> [!IMPORTANT]
> **📣 Enjoyed the session? [Check out the LinkedIn announcement](https://www.linkedin.com/feed/update/urn:li:activity:7532434434193747968) — please hit Like 👍 and Share 🔄 it with your friends and SRE/DevOps community!**

---

## 🧭 What's Inside

This repository powers the **PowerUpThinking (29 Nov 2026)** live session — four progressive modules showing how modern SREs and developers level up terminal speed, AI-assisted cluster triage, and runtime efficiency:

| Module | What It Demonstrates | Entry Point |
| :--- | :--- | :--- |
| **1. `zoxide/`** | Smarter directory jumping across deeply nested paths | [zoxide/README.md](./zoxide/README.md) |
| **2. `k8s_utilities/`** | Multi-cluster `k3d` setup (`demo1` & `demo2`), `krew` plugins (`view-secret`, `tree`, `neat`), `kubectx`/`kubens` aliases, and `KUBE_EDITOR` | [k8s_utilities/DEMO_GUIDE.md](./k8s_utilities/DEMO_GUIDE.md) |
| **3. `k8_skill/`** | `@k8_skill` — An AI Skill that maps plain English to safe, read-only `k3d` / `kubectl` diagnostics | [k8_skill/DEMO_GUIDE.md](./k8_skill/DEMO_GUIDE.md) |
| **4. `rust_magic/`** | `@rust_magic` — Convert a live Java Spring Boot service to standalone Rust with `rust-anything`, deploy to `k3d`, and benchmark with `k6` | [rust_magic/DEMO_GUIDE.md](./rust_magic/DEMO_GUIDE.md) |

---

## 🦀 Headline Demo: Rust Magic (`k3d-demo1` vs. `k3d-demo2`)

**`19.1×` faster p95 latency · `5.05×` higher throughput · `>99%` less pod memory · `95.3%` smaller container image**

```mermaid
flowchart LR
    J["☕ Java Spring Boot (k3d-demo1)<br/>📦 189Mi RSS · ⏱️ p95 43.35ms · 💾 334MB"]
    R["🦀 Rust Native Binary (k3d-demo2)<br/>📦 0Mi RSS · ⏱️ p95 2.27ms · 💾 15.7MB"]
    J -->|"rust-anything<br/>100% HTTP parity (5/5 replay)"| R

    style J fill:#713f12,stroke:#eab308,color:#ffffff
    style R fill:#14532d,stroke:#22c55e,color:#ffffff
```

### 📊 Observed `k6` Benchmark (15s, 20 VUs, 100% Passing Checks)

| Metric | ☕ Java Spring Boot (`demo1`) | 🦀 Rust (`demo2`) | 🚀 Rust Advantage |
| :--- | :---: | :---: | :---: |
| **Avg Latency** | `7.22ms` | `1.41ms` | **5.1× faster** |
| **p95 Latency** | `43.35ms` | `2.27ms` | **19.1× faster** |
| **Max Latency** | `696.14ms` | `52.97ms` | **13.1× lower spike** |
| **Throughput (`req/s`)** | `2,746.22 req/s` (`41,241` reqs) | `13,880.39 req/s` (`208,476` reqs) | **5.05× higher** |
| **Pod Memory (RSS)** | `189Mi` | `0Mi` | **>99% reduction** |
| **Pod CPU** | `210m` | `1m` | **99.5% reduction** |
| **Container Image Size** | `334MB` (`95MB` content) | `15.7MB` (`4.79MB` content) | **95.3% smaller (21.3×)** |

> [!TIP]
> **Why Rust Wins**: Ownership eliminates JVM heap & stop-the-world GC pauses (`696.14ms` → `52.97ms`), AOT compilation removes JIT warm-up and ships a `15.7MB` Alpine image, and `rust-anything app replay` proves 100% HTTP behavioral parity before cutover.

---

## 🚀 Quick Start

### 1. Spin Up Both `k3d` Clusters
```zsh
cd k8s_utilities
./setup.sh
source ./aliases.zsh
```
- `k3d-demo1` Traefik Ingress → `http://localhost:18080`
- `k3d-demo2` Traefik Ingress → `http://localhost:18081`

### 2. Run the Rust Magic Demo (Interactive Script or `@rust_magic` Prompts)
```zsh
cd rust_magic
./scripts/demo.sh deploy-java     # Build & deploy Java Spring Boot to k3d-demo1
./scripts/demo.sh loadtest-java   # Run k6 & capture Java baseline
./scripts/demo.sh deploy-rust     # Build & deploy Rust binary to k3d-demo2
./scripts/demo.sh loadtest-rust   # Run k6 & capture Rust metrics
./scripts/demo.sh compare         # Side-by-side comparison
```

Or drive the entire workflow conversationally using AI Agent Skills:
- `@k8_skill check cluster health across demo1 and demo2`
- `@rust_magic deploy the Java app`
- `@rust_magic run the load test on Java and capture latency and memory`
- `@rust_magic convert the Java app to Rust using rust-anything`
- `@rust_magic deploy the Rust app to k3d-demo2 and run the load test`

---

## 🧹 Cleanup

```zsh
./rust_magic/scripts/demo.sh reset   # Delete rust-magic namespaces, images, & build artifacts
./k8s_utilities/teardown.sh          # Tear down demo1 and demo2 k3d clusters
```
