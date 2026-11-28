# 3.01 API deprecations: migrate manifests to current versions

**Domain:** Application Observability and Maintenance • **Namespace:** `ex-3-01` • **Time:** ~12 min

## Context
Manifests from an old repository landed in `answers/3.01/manifests/`. They cannot be applied to
this 1.37 cluster because they use API versions that have been removed.

## Task
1. Fix every file in `answers/3.01/manifests/` so it uses current, stable API versions
   (watch out for fields that changed together with the version!).
2. Apply them to namespace `ex-3-01`. Also add Service `legacy-app` (port 80), which the Ingress refers to.
3. Save to `answers/3.01/ingress-api.txt` the API group/version in which this cluster serves the
   Ingress resource (format `group/version`).

## Criteria (checked by `ckad check 3.01`)
- The files no longer contain `v1beta`/`v2beta`, and the resources exist in the cluster.
- Deployment `legacy-app` has 2 ready replicas; the Ingress routes to `legacy-app:80`.
- `ingress-api.txt` contains the correct value.

<details>
<summary>💡 Hint</summary>

- `k api-resources | grep -i ingress`, `k api-versions`, `k explain ingress.spec.rules.http.paths.backend --api-version=networking.k8s.io/v1`
- `apps/v1` requires `spec.selector`. Ingress v1: `pathType` + `backend.service.name/port.number`.
- The `kubectl convert` plugin (separate install) can convert manifests – in the exam, rely on `kubectl explain`.
- Guide: "Deprecated API Migration Guide".
</details>

## Documentation
- https://kubernetes.io/docs/reference/using-api/deprecation-guide/
- https://kubernetes.io/docs/reference/using-api/deprecation-policy/
