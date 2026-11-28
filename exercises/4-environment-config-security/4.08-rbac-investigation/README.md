# 4.08 Authorization: analyze permissions and apply least privilege

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-08` • **Time:** ~10 min

## Context
`ex-4-08` contains the ServiceAccounts `alpha`, `beta`, `gamma` and several Roles and bindings.
Deployment **`reporter`** runs as `alpha` and needs to **read** Secrets (`get`, `list`).

## Task
1. Find out which account (ServiceAccount) can **delete** Secrets in `ex-4-08`. Save its name to `answers/4.08/sa.txt`.
2. Find out whether `beta` can list Pods in `ex-4-08`. Save `yes` or `no` to `answers/4.08/beta-pods.txt`.
3. Give account `alpha` **only** `get` and `list` on Secrets (Role `secret-reader`,
   RoleBinding `secret-reader-alpha`). Do not change the existing roles.

## Criteria (checked by `ckad check 4.08`)
- The files contain the correct answers.
- `alpha` can `get`/`list` Secrets but cannot create or delete them; `reporter` is ready.

<details>
<summary>💡 Hint</summary>

`k get rolebindings -o wide`, `k describe role X`, `k auth can-i delete secrets -n NS --as=system:serviceaccount:NS:SA`,
`k auth can-i --list --as=...`. A RoleBinding can reference a ClusterRole (e.g. `view`) – the permissions then apply only in the binding's namespace.
</details>

## Documentation
- https://kubernetes.io/docs/reference/access-authn-authz/rbac/
- https://kubernetes.io/docs/reference/access-authn-authz/authorization/#checking-api-access
