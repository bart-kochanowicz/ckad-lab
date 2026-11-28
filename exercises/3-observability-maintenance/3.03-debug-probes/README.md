# 3.03 Debugging: restarting Pods and a Service with no endpoints

**Domain:** Application Observability and Maintenance • **Namespace:** `ex-3-03` • **Time:** ~8 min

## Context
Ticket: "Service **`shop`** does not respond and the Pods of Deployment `shop` keep restarting."
The application (podinfo) listens on port **9898** and exposes `/healthz` and `/readyz`.

## Task
1. Find the causes (hint: there are two) and fix Deployment `shop` so that all 3 replicas
   are ready and stop restarting. Do not remove the probes – fix them.
2. Save to `answers/3.03/reason.txt` a single word: the value of the `reason` field of the container's last
   termination (`lastState.terminated.reason`) of any Pod **before** the fix.

## Criteria (checked by `ckad check 3.03`)
- Deployment `shop`: 3 ready replicas, the probes point to the correct paths and port.
- Service `shop` responds; `reason.txt` contains the correct value.

<details>
<summary>💡 Hint</summary>

`k describe pod` (Events section: `Liveness probe failed`, `Readiness probe failed`),
`k get pod X -o jsonpath='{.status.containerStatuses[0].lastState}'`, `k get endpointslices`.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/debug/debug-application/debug-pods/
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
