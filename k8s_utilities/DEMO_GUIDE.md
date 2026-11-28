# Kubernetes CLI, Context/Namespace Switchers & Krew Plugins Demo

## 1. Prerequisites & Setup

Ensure `krew` is installed and on your `PATH`:

```zsh
brew install krew
export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"
kubectl krew install view-secret tree neat
```

Load the demo aliases (`kvsecret`, `kcx`, `kns`, `kneat`) and `KUBE_EDITOR="antigravity-ide --wait"` in your current shell (or append [aliases.zsh](file:///Volumes/ga2_extcard/code/29_nov_demo/k8s_utilities/aliases.zsh) to `~/.zshrc`):

```zsh
source ./aliases.zsh
```

Test editing a live resource (first in `vi` to show the default, then in Antigravity IDE):

```zsh
# 1) Default terminal editor (vi)
KUBE_EDITOR=vi kubectl edit deployment fault-injector -n chaos-testing

# 2) Configured KUBE_EDITOR (Antigravity IDE)
kubectl edit deployment fault-injector -n chaos-testing
```

Spin up both `demo1` and `demo2` clusters and apply the SRE-themed manifests:

```zsh
./setup.sh
```

---

## 2. Fast Context & Namespace Switching (`kcx` / `kns`)

```zsh
# List all kubeconfig contexts
kcx

# Switch to demo1
kcx k3d-demo1

# List namespaces in demo1 (incident-response, observability, chaos-testing, slo-monitoring)
kns

# Switch to a namespace
kns incident-response

# Toggle back to the previous namespace or context with '-'
kns -
kcx k3d-demo2
kcx -
```

---

## 3. Cluster & Workload Health Checks (`kubectl`)

### Cluster overview
```zsh
kubectl get nodes -o wide
kubectl get pods -A
kubectl get events -A --sort-by='.lastTimestamp' | tail -n 20
```

### Troubleshooting intentional failures in `demo1`
```zsh
kubectx k3d-demo1

# 1) ImagePullBackOff / ErrImagePull in observability
kubens observability
kubectl get pods
kubectl describe pod -l app=trace-exporter

# 2) Resource contention (Pending: Insufficient cpu/memory) in chaos-testing
kubens chaos-testing
kubectl get pods
kubectl describe pod -l app=load-generator
```

### Troubleshooting intentional failures in `demo2`
```zsh
kubectx k3d-demo2

# 1) OOMKilled / CrashLoopBackOff in capacity-planning
kubens capacity-planning
kubectl get pods
kubectl describe pod -l app=memory-hog

# 2) ImagePullBackOff in release-engineering
kubens release-engineering
kubectl get pods
kubectl describe pod -l app=rollback-agent
```

---

## 4. `kubectl` Krew Plugins

### `view-secret` (`kvsecret`) — Decode Secrets in one step
Compare the two-step manual approach vs. `kvsecret` (`kubectl view-secret`):

```zsh
kcx k3d-demo1
kns incident-response

# Old way (two steps: jsonpath + base64 decode)
kubectl get secret pagerduty-api-credentials -o jsonpath='{.data.api-key}' | base64 -d; echo

# With krew view-secret plugin (one step)
kvsecret pagerduty-api-credentials
kvsecret pagerduty-api-credentials -a   # show all keys/values
```

Try it in `demo2` as well:
```zsh
kcx k3d-demo2
kvsecret oncall-bot-secrets -n oncall-automation -a
kvsecret archive-storage-creds -n postmortem-archive -a
```

### `tree` — Visualize resource ownership hierarchy
```zsh
kcx k3d-demo1
kubectl tree deployment pager-webhook -n incident-response
```

### `neat` (`kneat`) — Strip noisy cluster metadata from YAML
```zsh
# Compare raw YAML vs. neat YAML
kubectl get deployment pager-webhook -n incident-response -o yaml
kubectl get deployment pager-webhook -n incident-response -o yaml | kneat

# Show the colored diff between raw and neat YAML
git diff --no-index \
  <(kubectl get deployment pager-webhook -n incident-response -o yaml) \
  <(kubectl get deployment pager-webhook -n incident-response -o yaml | kneat)

# Compare line counts
kubectl get deployment pager-webhook -n incident-response -o yaml | wc -l
kubectl get deployment pager-webhook -n incident-response -o yaml | kneat | wc -l
```

---

## 5. Cleanup

```zsh
./teardown.sh
```

