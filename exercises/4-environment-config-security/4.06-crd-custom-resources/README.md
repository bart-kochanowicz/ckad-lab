# 4.06 CustomResourceDefinition: discover, use and create

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-06` • **Time:** ~10 min

## Context
The platform team installed a "backup operator" in the cluster, which provides its own resource type.
You do not know what it is called – you have to discover it.

## Task
1. Find the CRD in API group `stable.ckad.io`. Save the full resource name (`<plural>.<group>`) to `answers/4.06/crd.txt`.
2. Inspect the schema (`kubectl explain`) and create a resource of this type named **`daily`** in `ex-4-06`:
   schedule `0 2 * * *`, target `data-pvc`, retention 7 days.
3. Try to create a resource `invalid` with retention `0` – the API server should reject it (schema validation).
4. Create your own CRD: group `web.ckad.io`, version `v1`, kind `Website`, plural `websites`,
   scope `Namespaced`, field `spec.domain` (string, required). Then create a `Website` resource
   **`blog`** with `domain: blog.ckad.local` in `ex-4-06`.

## Criteria (checked by `ckad check 4.06`)
- `crd.txt` is correct; `Backup/daily` has the required fields; `invalid` does not exist.
- CRD `websites.web.ckad.io` is `Established` and `Website/blog` exists.

<details>
<summary>💡 Hint</summary>

`k get crd`, `k api-resources --api-group=stable.ckad.io`, `k explain backup.spec`, `k get bk -A`.
Operator = CRD + controller (usually a Deployment) that watches these resources and drives the world towards the state in `spec`.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/
- https://kubernetes.io/docs/concepts/extend-kubernetes/operator/
