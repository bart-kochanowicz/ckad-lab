# S04 – Security audit

**Type:** hardening, domain 4 • **Namespace:** `s04-secure` • **Time:** ~25 min • **Points:** 20

## Story
An auditor reviewed namespace `s04-secure` and listed findings. You have to fix them **without application downtime**.

| # | Auditor's finding |
|---|----------------|
| A1 | Deployment `legacy-api` has the database password in plain text in `env` (`DB_PASSWORD`). |
| A2 | ServiceAccount `legacy-api` has the `edit` role through RoleBinding `legacy-api-edit` – but the app only reads ConfigMaps. |
| A3 | `legacy-worker` does not use the Kubernetes API, yet it has a token mounted. |
| A4 | Containers run as root, without restrictions. |
| A5 | The namespace does not enforce Pod Security Standards. |

## Tasks
1. **(4 pts)** A1: create Secret `legacy-api-db` with key `db-password` (value: the current password), mount it in `legacy-api`
   as the file `/etc/secrets/db-password` and **remove** the `DB_PASSWORD` variable.
2. **(4 pts)** A2: delete `legacy-api-edit`; create Role `configmap-reader` (`get`, `list` on `configmaps`) and RoleBinding
   `legacy-api-configmaps` for SA `legacy-api`.
3. **(2 pts)** A3: disable token mounting in the `legacy-worker` Pods.
4. **(6 pts)** A4: both Deployments must comply with the `restricted` profile. Switch `legacy-api` to the image
   `nginxinc/nginx-unprivileged:1.27-alpine` (port 8080) with `readOnlyRootFilesystem: true` (nginx needs a writable `/tmp`).
   `legacy-worker` must run as UID 65534.
5. **(4 pts)** A5: enforce `restricted` in the namespace and make sure both Deployments have all their new Pods ready.

<details>
<summary>💡 Hints</summary>

Order matters: if you enable PSA first, new Pods of non-compliant Deployments will not be created
(old ones keep running until they restart). `k label ns s04-secure pod-security.kubernetes.io/enforce=restricted --dry-run=server`
shows warnings for the existing Pods.
</details>
