# Intent-to-kubectl & k3d Command Reference

Use this mapping to translate natural-language questions into **strictly read-only** commands. Always pass `--context k3d-<cluster>` (or `-A` for all namespaces when no namespace is specified).

---

## 1. Cluster & Node Discovery (`k3d` + `kubectl`)

| User Intent | Read-Only Commands |
| :--- | :--- |
| *"What clusters do we have?"* | `k3d cluster list` |
| *"Show k3d nodes / containers"* | `k3d node list` |
| *"Check cluster & control plane health"* | `kubectl --context k3d-<name> cluster-info` <br> `kubectl --context k3d-<name> get nodes -o wide` |
| *"Node CPU / memory usage"* | `kubectl --context k3d-<name> top nodes` |

---

## 2. Pod & Workload Health

| User Intent | Read-Only Commands |
| :--- | :--- |
| *"Are all pods healthy?"* / *"Overall health check"* | `kubectl --context k3d-<name> get pods -A -o wide` <br> `kubectl --context k3d-<name> get events -A --sort-by='.lastTimestamp' \| tail -n 25` |
| *"What is failing / crashing?"* | `kubectl --context k3d-<name> get pods -A --field-selector=status.phase!=Running,status.phase!=Succeeded` |
| *"Why is `<pod>` failing?"* | `kubectl --context k3d-<name> describe pod <pod> -n <ns>` <br> `kubectl --context k3d-<name> logs <pod> -n <ns> --tail=50` <br> `kubectl --context k3d-<name> logs <pod> -n <ns> --previous --tail=50` |
| *"Show deployments / rollout status"* | `kubectl --context k3d-<name> get deployments,statefulsets,daemonsets -A -o wide` |
| *"Top resource-consuming pods"* | `kubectl --context k3d-<name> top pods -A --sort-by=memory` <br> `kubectl --context k3d-<name> top pods -A --sort-by=cpu` |

---

## 3. Networking, Services & Storage

| User Intent | Read-Only Commands |
| :--- | :--- |
| *"Check services & endpoints"* | `kubectl --context k3d-<name> get svc,endpoints -A` |
| *"Check ingress / routes"* | `kubectl --context k3d-<name> get ingress -A` |
| *"Check persistent volumes / claims"* | `kubectl --context k3d-<name> get pvc,pv -A` |

---

## 4. Blocked / Mutating Requests (Refuse & Advise)

If the user asks for any of the following, **do NOT execute**. Explain that it is not allowed in read-only mode, provide the command, and warn them to execute with caution:

| User Request | Action | Command to Suggest (Execute with Caution) |
| :--- | :--- | :--- |
| *"Restart pod / deployment"* | ❌ Blocked | `kubectl --context k3d-<name> rollout restart deployment/<dep> -n <ns>` |
| *"Delete pod / deployment"* | ❌ Blocked | `kubectl --context k3d-<name> delete pod <pod> -n <ns>` |
| *"Scale replicas to N"* | ❌ Blocked | `kubectl --context k3d-<name> scale deployment/<dep> --replicas=<N> -n <ns>` |
| *"Apply YAML manifest"* | ❌ Blocked | `kubectl --context k3d-<name> apply -f <file.yaml>` |
| *"Shell into pod"* | ❌ Blocked | `kubectl --context k3d-<name> exec -it <pod> -n <ns> -- /bin/sh` |
| *"Start / stop / delete k3d cluster"* | ❌ Blocked | `k3d cluster start\|stop\|delete <name>` |
