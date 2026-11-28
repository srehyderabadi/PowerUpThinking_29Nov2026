# Output Format & Beautification Guide

Present every diagnostic response as a **crisp, scannable health-check report**—never a raw wall of `kubectl` text.

---

## 1. Visual Language & Emoticons

Use consistent status emoticons and domain icons:

* **Health Status:**
  * `🟢` / `✅` **Healthy** — Running, Ready, 0 recent restarts
  * `🟡` / `⚠️` **Degraded / Warning** — Pending, high restarts, partial replicas, warning events
  * `🔴` / `❌` **Critical / Failing** — CrashLoopBackOff, ImagePullBackOff, OOMKilled, NotReady, Stopped
  * `🔵` / `ℹ️` **Info / Completed** — Succeeded jobs, informational notes
* **Resource Icons:** `☸️` Cluster · `🖥️` Node · `📦` Pod · `🚀` Deployment · `🌐` Service/Ingress · `📜` Logs/Events · `💾` Storage

---

## 2. Color-Coded Mermaid Diagram

Include a compact `mermaid` flowchart to visualize cluster health at a glance, using `style` directives for color formatting:

```mermaid
flowchart LR
    C["☸️ k3d-demo-cluster<br/>🟢 Healthy"] --> N1["🖥️ k3d-demo-server-0<br/>✅ Ready"]
    C --> N2["🖥️ k3d-demo-agent-0<br/>✅ Ready"]
    N1 --> P1["📦 coredns (2/2)<br/>✅ Running"]
    N2 --> P2["📦 api-web (2/3)<br/>⚠️ Degraded"]
    N2 --> P3["📦 worker-job (0/1)<br/>❌ CrashLoopBackOff"]

    style C fill:#14532d,stroke:#22c55e,color:#ffffff
    style N1 fill:#14532d,stroke:#22c55e,color:#ffffff
    style N2 fill:#14532d,stroke:#22c55e,color:#ffffff
    style P1 fill:#14532d,stroke:#22c55e,color:#ffffff
    style P2 fill:#713f12,stroke:#eab308,color:#ffffff
    style P3 fill:#7f1d1d,stroke:#ef4444,color:#ffffff
```

*(Note: Keep node labels simple, quote labels with parentheses/special characters, and avoid HTML tags other than `<br/>` if needed—or use plain spaces/newlines inside quoted labels.)*

---

## 3. Report Structure Template

Follow this exact structure so every response stays crisp:

1. **Header Banner**
   * `### ☸️ Cluster Health Check: <cluster-name> — 🟢 HEALTHY / 🟡 DEGRADED / 🔴 CRITICAL`
   * One-line summary (e.g., *"2/2 nodes Ready · 14/15 pods Running · 1 pod in CrashLoopBackOff"*).
2. **Visual Status Map** (`mermaid` diagram with green/amber/red color styles).
3. **Component Breakdown Table** (only key metrics & anomalies—summarize healthy namespaces in one row rather than listing 50 healthy pods):

   | Component | Status | Details / Annotation |
   | :--- | :---: | :--- |
   | 🖥️ Nodes | `✅ 2/2 Ready` | `k3d-dev-server-0`, `k3d-dev-agent-0` (v1.35.5-k3s1) |
   | 📦 Workloads | `⚠️ 14/15` | 14 Running · 1 `CrashLoopBackOff` (`auth-api`) |
   | 📜 Recent Events | `⚠️ 2 Warnings` | Back-off restarting failed container in `default/auth-api` |

4. **Annotated Findings & Root Cause** (using GitHub-style alerts):
   * `> [!WARNING]` or `> [!CAUTION]` for any failing pods, OOMKills, or image pull errors, with the key log/event line.
   * `> [!TIP]` for read-only follow-up questions the user can ask (e.g., *"Ask me to inspect logs for `auth-api`"*), or—if a fix requires a mutating command—provide the exact command in a `> [!CAUTION]` block with a reminder to execute with caution.
