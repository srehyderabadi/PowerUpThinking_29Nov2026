# Rust Magic Demo Guide: Java (`demo1`) vs. Rust (`demo2`) on `k3d`

This demo deploys the **Java Spring Boot** service to **`k3d-demo1`** and the **Rust** service (converted via [`rust-anything`](https://github.com/erkamyaman/rust-anything)) to **`k3d-demo2`**, then runs the exact same `k6` load test against both clusters to compare **response times**, **throughput**, **memory utilization**, **image size**, and **cold-start speed**.

> **Prerequisites**: Follow [INSTALLATION.md](file:///Volumes/ga2_extcard/code/29_nov_demo/rust_magic/INSTALLATION.md) first to install `rust-anything` (and ensure `~/.cargo/bin` is on your `PATH`), JDK 21, and Maven.

---

## 0. Quick Prompts (`@rust_magic`) & Helper Script

Mention `@rust_magic` in chat (just like `@k8_skill` — it automatically picks up [SKILL.md](file:///Volumes/ga2_extcard/code/29_nov_demo/rust_magic/SKILL.md)) or run [demo.sh](file:///Volumes/ga2_extcard/code/29_nov_demo/rust_magic/scripts/demo.sh) directly (`./scripts/demo.sh` opens an interactive menu):

| Demo Action | Prompt (`@rust_magic`) | Script Command |
| :--- | :--- | :--- |
| **Deploy Java** | `@rust_magic deploy the Java app to k3d-demo1` | `./scripts/demo.sh deploy-java` |
| **Load Test Java** | `@rust_magic run the load test on Java and capture latency and memory` | `./scripts/demo.sh loadtest-java` |
| **Convert to Rust** | `@rust_magic convert the Java app to Rust using rust-anything` | `./scripts/demo.sh convert-rust` |
| **Deploy & Test Rust** | `@rust_magic deploy the Rust app to k3d-demo2 and run the load test` | `./scripts/demo.sh deploy-rust && ./scripts/demo.sh loadtest-rust` |
| **Compare Both** | `@rust_magic run the load test on both Java and Rust and show the visual comparison` | `./scripts/demo.sh compare` |
| **Reset Demo** | `@rust_magic reset the demo across both clusters` | `./scripts/demo.sh reset` |

---

## 1. Deploy & Load Test Java Spring Boot on `k3d-demo1`

### Build, import into `demo1`, and deploy

```zsh
cd /Volumes/ga2_extcard/code/29_nov_demo/rust_magic

docker build -t rust-magic-java:1.0.0 ./java-app
k3d image import rust-magic-java:1.0.0 -c demo1

kubectl --context k3d-demo1 apply -f k8s/namespace.yaml
kubectl --context k3d-demo1 apply -f k8s/java-deployment.yaml
kubectl --context k3d-demo1 rollout status deployment/rust-magic-java -n rust-magic
```

### Expose via Traefik Ingress & smoke test (`demo1`)

`k8s/java-deployment.yaml` creates a Traefik `Ingress` (`ingressClassName: traefik`).  
`k8s_utilities/setup.sh` maps `demo1`'s Traefik LoadBalancer (`80@loadbalancer`) directly to `localhost:18080` (and `demo2` to `localhost:18081`) — no `kubectl port-forward` needed.

Verify it responds:

```zsh
curl -s http://localhost:18080/health
curl -s http://localhost:18080/api/items
curl -s -X POST http://localhost:18080/api/compute \
  -H "Content-Type: application/json" \
  -d '{"input":"rust-magic-demo","rounds":500}'
```

### Run the `k6` load test & check memory (`demo1`)

```zsh
TARGET_URL=http://localhost:18080 k6 run loadtest/loadtest.js
kubectl --context k3d-demo1 top pod -n rust-magic
```

---

## 2. Convert to Rust Using `rust-anything`

You can run the conversion **with your AI coding agent** using the `rust-anything` skill, or step through the CLI commands directly.

### Option A: Using the `rust-anything` Skill in Your Agent

Ask your agent:

> "Using the `rust-anything` skill, convert `@java-app` into a standalone Rust HTTP server (`axum` / `tokio`) in `java-app/rust/app`, verify every recorded HTTP case matches with `rust-anything app replay` and `rust-anything gate`, and expose port `8080`."

### Option B: Step-by-Step `rust-anything` CLI Commands

> **Working directory**: All `rust-anything` porting commands below must be run from inside the Java app root (`/Volumes/ga2_extcard/code/29_nov_demo/rust_magic/java-app`), where `pom.xml` lives.
>
> **Does the Java app need to be running or port-forwarded?** **No.** `rust-anything app record` launches and stops the local Java JAR on `127.0.0.1:8080` itself. Leave local port `8080` free (having `k3d` Traefik exposed on `localhost:18080` will not conflict).

```zsh
cd /Volumes/ga2_extcard/code/29_nov_demo/rust_magic/java-app

# 1. Analyze the Java codebase and plan the port
mkdir -p rust
rust-anything analyze . -o rust/plan.md --whole-app

# 2. Build the Java JAR locally (for recording)
mvn package -DskipTests -B

# 3. Record HTTP behavior against the running Java app
# (-XX:-UsePerfData avoids JVM perf warning noise on stdout)
rust-anything app record . --http http://127.0.0.1:8080 -- \
  java -XX:-UsePerfData -jar target/rust-magic-java-1.0.0.jar

# 4. Scaffold the Rust front-door proxy in rust/app
rust-anything app front-door .

# 5. Port units & wire them into Rust, verifying 100% HTTP replay match
rust-anything app replay .
rust-anything gate rust/app

# 6. Lift to a pure standalone Rust binary (removes Java fallback)
rust-anything app lift .
rust-anything app replay .
```

*(Note: Ensure `rust/app/Cargo.toml` produces the binary named `app` or update `k8s/rust.Dockerfile` `COPY --from=build /app/target/release/<binary_name>` to match your crate's binary name.)*

---

## 3. Deploy & Load Test Rust on `k3d-demo2`

### Build, import into `demo2`, and deploy

```zsh
cd /Volumes/ga2_extcard/code/29_nov_demo/rust_magic

docker build -f k8s/rust.Dockerfile -t rust-magic-rust:1.0.0 ./java-app/rust/app
k3d image import rust-magic-rust:1.0.0 -c demo2

kubectl --context k3d-demo2 apply -f k8s/namespace.yaml
kubectl --context k3d-demo2 apply -f k8s/rust-deployment.yaml
kubectl --context k3d-demo2 rollout status deployment/rust-magic-rust -n rust-magic
```

### Expose via Traefik Ingress & run the exact same `k6` load test (`demo2`)

`demo2`'s Traefik LoadBalancer (`80@loadbalancer`) is mapped directly to `localhost:18081`.

Run `k6` and check memory:

```zsh
TARGET_URL=http://localhost:18081 k6 run loadtest/loadtest.js
kubectl --context k3d-demo2 top pod -n rust-magic
```

---

## 4. Side-by-Side Comparison (`demo1` Java vs. `demo2` Rust)

Run these commands during the demo to show the contrast live:

```zsh
# 1. Pod memory & CPU usage across both clusters
echo "=== demo1 (Java Spring Boot) ==="
kubectl --context k3d-demo1 top pod -n rust-magic
echo "=== demo2 (Rust) ==="
kubectl --context k3d-demo2 top pod -n rust-magic

# 2. Container image size comparison
docker images | grep rust-magic

# 3. Run identical k6 load tests back-to-back
TARGET_URL=http://localhost:18080 k6 run loadtest/loadtest.js
TARGET_URL=http://localhost:18081 k6 run loadtest/loadtest.js
```

### Key Rust Features to Highlight in the Demo

| Dimension | Java Spring Boot (`demo1`) | Rust (`demo2`) | Why Rust Wins |
| :--- | :--- | :--- | :--- |
| **Memory Footprint** | ~150–300+ MiB RSS (JVM + heap + metaspace) | ~5–20 MiB RSS | **Ownership & borrowing** (compile-time memory management, no GC heap overhead) |
| **Tail Latency (`p95`/`p99`)** | Higher + occasional spikes | Consistently sub-millisecond / low ms | **No Garbage Collector** (zero stop-the-world GC pauses under load) |
| **Startup Time** | Several seconds (JVM + Spring context) | Milliseconds | **Ahead-of-Time (AOT) native binary** (no JIT warm-up or reflection scan) |
| **Container Image Size** | ~250–300+ MB (JRE + fat JAR) | ~15–25 MB (Alpine + static binary) | **Zero-cost abstractions & single binary** (no runtime required in container) |
| **Behavioral Safety** | Verified by unit tests | Verified by `rust-anything` replay + `gate` | **100% HTTP parity** proved against recorded Java responses |

---

## 5. Delete / Reset (Cleanup for Live Demos)

```zsh
# 1. Delete namespaces from both clusters
kubectl --context k3d-demo1 delete namespace rust-magic --ignore-not-found
kubectl --context k3d-demo2 delete namespace rust-magic --ignore-not-found

# 2. Remove local Docker images
docker rmi -f rust-magic-java:1.0.0 rust-magic-rust:1.0.0 2>/dev/null || true

# 3. Remove generated rust-anything output and Maven target
rm -rf /Volumes/ga2_extcard/code/29_nov_demo/rust_magic/java-app/rust
rm -rf /Volumes/ga2_extcard/code/29_nov_demo/rust_magic/java-app/target
```

---

## 6. Live Demo Timing Reference

Observed wall-clock timings from a dry run (with Docker base layers cached) to help plan a live session:

| Stage / Instruction | Total Wall Time | Core Execution | Notes & Potential Bottlenecks |
| :--- | :---: | :---: | :--- |
| **1. Deploy Java (`deploy-java`)** | ~1m 29s | ~50s | Docker build (`2.2s` cached; add ~20–40s if cold Maven cache) + `k3d` image import & rollout (~39s) + Traefik health check (`8s`) |
| **2. Load Test Java (`loadtest-java`)** | ~32s | ~32s | `15s` `k6` run + `kubectl top pod` + `docker images` |
| **3. Convert to Rust (`convert-rust`)** | ~2m – 7.5m | ~2m – 3m | `analyze` (`2s`), `app record` + `app front-door` (`~47s`), `cargo build --release` (`8.64s`), `app replay` (`27s`). Can expand to ~7.5m if host `mvn`/`java` are missing, port `8080` is occupied, or `rust-anything` flags need iteration (`--no-traps`, `--normalize key-order`). |
| **4. Deploy & Load Test Rust (`deploy-rust` + `loadtest-rust`)** | ~1m 41s | ~1m 28s | Docker `rust:1-alpine` build (`29.5s`, incl. `18.6s` `cargo build --release`) + `k3d` import & rollout (`~27s`) + `15s` `k6` run & metrics (`~31s`) |

### Live Presentation Tips

- **Fast & Safe (~3–4 min active time)**: Pre-convert `java-app/rust/app` beforehand, then run **Deploy Java → Load Test Java → `rust-anything app replay` (~15s) → Deploy & Load Test Rust → Side-by-Side Comparison** live.
- **Full End-to-End Live (~6–8 min active time)**: Pre-warm Docker caches (`maven:3.9-eclipse-temurin-21`, `eclipse-temurin:21-jre-alpine`, `rust:1-alpine`, `alpine:3.21`), ensure `mvn` and JDK 21 are on `PATH` (or record via Docker with `$PORT`), and keep local port `8080` free.
