# 5.04 NetworkPolicy: default deny and podSelector/namespaceSelector rules

**Domain:** Services and Networking • **Namespace:** `ex-5-04` • **Time:** ~12 min

## Context
`ex-5-04` runs three tiers: `frontend` (`app=frontend`), `backend` (`app=backend`, Service `backend:80` → 5678)
and `db` (`app=db`, Service `db:80` → 5678). Namespace `ex-5-04-mon` (label `team=monitoring`) holds monitoring tools.

## Task
Create these policies in `ex-5-04`:
1. **`default-deny-ingress`** – blocks all incoming traffic to every Pod in the namespace.
2. **`allow-frontend-to-backend`** – lets TCP traffic on port **5678** into the `app=backend` Pods from:
   - `app=frontend` Pods in the same namespace,
   - **any** Pod in namespaces labeled `team=monitoring`.
3. **`allow-backend-to-db`** – lets traffic into the `app=db` Pods only from `app=backend` Pods (port 5678).

## Criteria (checked by `ckad check 5.04`, by testing real connections)
- frontend → backend ✅, frontend → db ❌, backend → db ✅, unlabeled Pod → backend ❌.
- monitoring (`ex-5-04-mon`) → backend ✅, other namespace → backend ❌.

<details>
<summary>💡 Hint</summary>

A `podSelector` **and** a `namespaceSelector` in **one** `from` element = AND; two separate elements (`- podSelector`, `- namespaceSelector`) = OR.
A bare `podSelector` in `from` only matches the policy's own namespace. The port in the policy is the **Pod** port (5678), not the Service port.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/services-networking/network-policies/
