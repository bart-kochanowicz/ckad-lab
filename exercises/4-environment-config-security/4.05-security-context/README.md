# 4.05 SecurityContext: user, capabilities, read-only root filesystem

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-05` • **Time:** ~10 min

## Context
Deployment **`secure-app`** (`nginxinc/nginx-unprivileged:1.27-alpine`, port 8080) has no
security settings at all.

## Task
Modify Deployment `secure-app`:
1. At **Pod** level: `runAsUser: 101`, `runAsGroup: 101`, `fsGroup: 101`, `runAsNonRoot: true`,
   seccomp profile `RuntimeDefault`.
2. At **container** level: `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem: true`,
   capabilities: drop all (`ALL`) and add only `NET_BIND_SERVICE`.
3. The application must keep working – nginx needs a writable `/tmp` directory
   (use an `emptyDir` volume).

## Criteria (checked by `ckad check 4.05`)
- All fields are set; the Deployment is ready and the process runs as UID 101.
- Writing to the container filesystem (outside `/tmp`) is impossible; the application responds on 8080.

<details>
<summary>💡 Hint</summary>

`spec.template.spec.securityContext` (Pod) vs `spec.template.spec.containers[].securityContext` (container) –
container fields override the Pod. `capabilities` and `readOnlyRootFilesystem` exist **only** at container level,
`fsGroup` only at Pod level. Diagnosis: `k logs`, `k exec ... -- id`.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/configure-pod-container/security-context/
