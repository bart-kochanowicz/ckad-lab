# 4.09 Admission control: ValidatingAdmissionPolicy (CEL)

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-09` • **Time:** ~10 min

## Context
An API request goes through: **authentication → authorization → admission (mutating → validating)** → storage in etcd.
ValidatingAdmissionPolicy (GA since 1.30) lets you write validation rules in CEL without a webhook.

## Task
1. Create the `ValidatingAdmissionPolicy` **`max-replicas`** which, for `CREATE` and `UPDATE` operations
   on `deployments` (group `apps`, version `v1`), requires `object.spec.replicas <= 5`
   with the message `max 5 replicas`.
2. Create the `ValidatingAdmissionPolicyBinding` **`max-replicas-binding`** with action `Deny`, covering only
   namespaces labeled `ckad-vap=enabled`.
3. Label namespace `ex-4-09` with `ckad-vap=enabled`.
4. Check that a Deployment with 6 replicas is rejected, and create Deployment **`ok`** (`nginx:1.27-alpine`, 3 replicas).

## Criteria (checked by `ckad check 4.09`)
- The policy and the binding exist with the required fields; a Deployment with 6 replicas is rejected in `ex-4-09`.
- Deployment `ok` has 3 replicas.

<details>
<summary>💡 Hint</summary>

A YAML template is on the "Validating Admission Policy" docs page. A policy without a binding does nothing.
Test without creating anything: `k create deploy x --image=nginx --replicas=6 --dry-run=server`.
</details>

## Documentation
- https://kubernetes.io/docs/reference/access-authn-authz/validating-admission-policy/
- https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/
