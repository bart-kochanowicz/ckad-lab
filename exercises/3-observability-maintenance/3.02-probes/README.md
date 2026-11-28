# 3.02 Startup, liveness and readiness probes

**Domain:** Application Observability and Maintenance • **Namespace:** `ex-3-02` • **Time:** ~8 min

## Context
Deployment **`podinfo`** (port 9898) has no probes – Kubernetes cannot tell whether the application
is ready or has hung. The application exposes `/healthz` (liveness) and `/readyz` (readiness).

## Task
Add to the `podinfo` container:
1. **startupProbe**: HTTP GET `/healthz` on port 9898, `periodSeconds: 2`, `failureThreshold: 30`.
2. **livenessProbe**: HTTP GET `/healthz` on port 9898, `periodSeconds: 10`, `failureThreshold: 3`.
3. **readinessProbe**: HTTP GET `/readyz` on port 9898, `initialDelaySeconds: 3`, `periodSeconds: 5`.

## Criteria (checked by `ckad check 3.02`)
- All three probes have the required parameters, the Deployment has 2 ready replicas.

<details>
<summary>💡 Hint</summary>

`k edit deploy podinfo` or `k get deploy podinfo -o yaml > d.yaml`. Until the startupProbe succeeds,
liveness and readiness probes do not run – this protects slow-starting applications from being restarted.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
