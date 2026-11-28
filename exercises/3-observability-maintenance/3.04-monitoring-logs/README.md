# 3.04 CLI monitoring and container logs

**Domain:** Application Observability and Maintenance • **Namespace:** `ex-3-04` • **Time:** ~8 min

## Context
Several applications run in `ex-3-04`. The team needs a quick diagnosis and `kubectl` is the only tool.
(Metrics show up about 1 minute after the Pods start.)

## Task
Save the results in the `answers/3.04/` directory:
1. `top-pod.txt` – the **name of the Pod** using the most CPU in namespace `ex-3-04` (just the name).
2. `worker-previous.log` – the logs of the **previous** (crashed) instance of the container in Pod `worker`.
3. `audit.log` – the logs of container `audit` in Pod `multi` (the Pod has two containers).
4. `nodes.txt` – CPU/memory usage of all nodes (output of `kubectl top`).
5. `events.txt` – the events of namespace `ex-3-04` sorted by creation time.

## Criteria (checked by `ckad check 3.04`)
- Every file has the correct content.

<details>
<summary>💡 Hint</summary>

`k top pod --sort-by=cpu --no-headers`, `k logs POD -p` (`--previous`), `k logs POD -c CONTAINER`,
`k top node`, `k get events --sort-by=.metadata.creationTimestamp` or `k events`.
</details>

## Documentation
- https://kubernetes.io/docs/reference/kubectl/quick-reference/#interacting-with-running-pods
- https://kubernetes.io/docs/tasks/debug/debug-cluster/resource-metrics-pipeline/
