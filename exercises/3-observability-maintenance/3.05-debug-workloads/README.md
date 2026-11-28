# 3.05 Debugging: ImagePullBackOff, CreateContainerConfigError, OOMKilled

**Domain:** Application Observability and Maintenance • **Namespace:** `ex-3-05` • **Time:** ~12 min

## Context
None of the three Deployments in `ex-3-05` (`frontend`, `backend`, `worker`) works correctly.

## Task
1. Diagnose and fix each Deployment so that all of them have ready replicas:
   - `frontend` should use the image `nginx:1.27-alpine`,
   - `backend` should read `DB_HOST` from an **existing** ConfigMap (do not create a new one),
   - `worker` needs more memory: set its memory limit to `128Mi` (leave the request unchanged).
2. Save to `answers/3.05/worker-reason.txt` the termination reason (`reason`) of the `worker` container before the fix.

## Criteria (checked by `ckad check 3.05`)
- `frontend`, `backend`, `worker` have ready replicas; `worker-reason.txt` = the correct reason.

<details>
<summary>💡 Hint</summary>

Diagnosis order: `k get pods` (STATUS) → `k describe pod` (Events) → `k logs [-p]` →
`k get pod -o yaml` (`state`/`lastState`). To look inside running containers without a shell:
`k debug -it POD --image=busybox:1.36 --target=CONTAINER`.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/debug/debug-application/debug-running-pod/
- https://kubernetes.io/docs/tasks/configure-pod-container/assign-memory-resource/
