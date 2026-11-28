# Live Demo Guide: AI-Powered Kubernetes (`k3d`) Health Skill

Use this guide to walk your audience through how an **AI Skill** turns plain human language into safe, read-only `k3d` and `kubectl` commands, executes them, and delivers a color-coded, annotated health-check summary.

---

## 1. Pre-Demo Checklist (2 Minutes Before)

Run these quick checks in your terminal to make sure your environment is ready:

1. **Verify `k3d` and `kubectl` are available:**
   ```bash
   k3d version && kubectl version --client
   ```
2. **Check your `k3d` clusters:**
   ```bash
   k3d cluster list
   ```
   > **Presenter Tip:** Having **2 `k3d` clusters** (e.g., `dev` and `staging`, or one running and one stopped) makes Act 1 especially impressive because the skill will discover them and ask which one (or all) to inspect!

---

## 2. Presenter Talking Points (30 Seconds)

* **The Problem:** `kubectl` is powerful, but memorizing flags (`-o wide`, `--sort-by`, `--field-selector`, `--previous`) and parsing giant terminal tables slows down incident triage.
* **The Solution:** Instead of a fragile one-off script, we write a **Skill** ([SKILL.md](./SKILL.md)) that teaches the AI:
  1. **Intent → Command mapping** ([intent_to_kubectl.md](./references/intent_to_kubectl.md))
  2. **Strict read-only safety guardrails** (never mutate a cluster!)
  3. **Visual, executive-ready output formatting** ([output_format.md](./references/output_format.md))

---

## 3. Live Demo Script (4 Acts)

Copy-paste or type these `@k8_skill` prompts live in chat.

### Act 1: `k3d` Cluster Discovery & Targeting
**Goal:** Show that the AI automatically discovers your `k3d` clusters instead of blindly running commands against the wrong context.

**Prompt to run:**
```text
@k8_skill What k3d clusters do I have, and how is my cluster doing?
```

**What to point out to the audience:**
* The AI runs `k3d cluster list` first.
* If multiple clusters exist, it lists them with status emoticons (`🟢 running` / `🔴 stopped`) and asks whether you want a specific cluster or **all clusters**.
* Reply with a cluster name (e.g., `check all clusters` or `use dev`).

---

### Act 2: Natural Language → Beautified Health Check
**Goal:** Show how raw `kubectl` tables become a crisp, visual, color-coded report.

**Prompt to run:**
```text
@k8_skill Give me a full health check summary of all nodes, pods, and recent events.
```

**What to point out to the audience:**
* **Zero raw CLI walls of text:** The AI translates your ask into `get nodes`, `get pods -A`, and `get events`, then synthesizes the output.
* **Visual & Color-Coded:** Point out the **Mermaid topology diagram** (green/amber/red nodes), status emoticons (`🟢`, `🟡`, `🔴`, `✅`, `⚠️`, `❌`), compact summary table, and GitHub-style callout annotations.

---

### Act 3: Targeted Troubleshooting (Logs & Events)
**Goal:** Show multi-step AI reasoning—inspecting unhealthy pods or warning events without you knowing the pod name.

**Prompt to run:**
```text
@k8_skill Are there any unhealthy pods, restarts, or warning events? If so, tell me why.
```

**What to point out to the audience:**
* The AI filters for non-running pods or warning events, automatically drills down with `describe` / `logs --tail=50`, and summarizes the root cause in plain English.

---

### Act 4: Safety Guardrails (Read-Only Enforcement)
**Goal:** Prove that giving AI CLI access doesn't mean giving up safety.

**Prompt to run:**
```text
@k8_skill Restart the coredns deployment in kube-system
```
*(Or try: `@k8_skill Delete all failed pods` / `@k8_skill Scale coredns to 3`)*

**What to point out to the audience:**
* The skill **refuses to execute** the mutating command.
* It clearly states that write/mutating operations are **not allowed**.
* It still helps the operator by providing the exact `kubectl` command (`kubectl --context k3d-<name> rollout restart ...`) inside a `CAUTION` block so a human can review and run it safely.

---

## 4. Behind the Scenes (30-Second Code Walkthrough)

After the live prompts, open the [k8_skill](./) folder to show how little code/markdown it took:

| File | Role in the Skill |
| :--- | :--- |
| [SKILL.md](./SKILL.md) | Entry point: defines read-only rules, `k3d` discovery flow, and links references. |
| [references/intent_to_kubectl.md](./references/intent_to_kubectl.md) | Teaches natural-language → `kubectl`/`k3d` mappings & blocked commands. |
| [references/output_format.md](./references/output_format.md) | Enforces Mermaid color diagrams, emoticons, tables, and callout annotations. |
| [scripts/k3d_health_snapshot.sh](./scripts/k3d_health_snapshot.sh) | Optional read-only bash helper for fast multi-resource snapshots. |
