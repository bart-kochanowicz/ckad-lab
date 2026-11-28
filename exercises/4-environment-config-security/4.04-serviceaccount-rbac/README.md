# 4.04 ServiceAccount, Role, RoleBinding and tokens

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-04` • **Time:** ~10 min

## Task
1. Create ServiceAccount **`pod-reader`**.
2. Create Role **`read-pods`** with `get`, `list`, `watch` on `pods` and `get` on `pods/log`.
3. Bind the role to the account with RoleBinding **`pod-reader-binding`**.
4. Create Deployment **`monitor`** (`busybox:1.36`, `sleep infinity`) that runs as `pod-reader`.
5. Create ServiceAccount **`no-api`** with automatic token mounting **disabled**, and Deployment
   **`batch`** (`busybox:1.36`, `sleep infinity`) that uses it.
6. Generate a short-lived token (1h) for `pod-reader` and save it to `answers/4.04/token.txt`.

## Criteria (checked by `ckad check 4.04`)
- `pod-reader` can list Pods and read logs, but **cannot** delete Pods or read Secrets.
- `monitor` uses `pod-reader`; the `batch` Pods have no API token mounted.
- `token.txt` contains a JWT.

<details>
<summary>💡 Hint</summary>

`k create sa`, `k create role read-pods --verb=get,list,watch --resource=pods` (add pods/log in YAML),
`k create rolebinding ... --role=read-pods --serviceaccount=NS:SA`, `k set serviceaccount deploy/monitor pod-reader`,
`k auth can-i list pods --as=system:serviceaccount:ex-4-04:pod-reader -n ex-4-04`, `k create token SA --duration=1h`.
</details>

## Documentation
- https://kubernetes.io/docs/reference/access-authn-authz/rbac/
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/
