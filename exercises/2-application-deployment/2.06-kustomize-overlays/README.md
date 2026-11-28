# 2.06 Kustomize: base + prod overlay

**Domain:** Application Deployment • **Namespace:** `ex-2-06` • **Time:** ~12 min

## Context
`answers/2.06/base/` contains a Kustomize base (Deployment + Service `web`).
**Do not modify the base.**

## Task
Create the overlay `answers/2.06/overlays/prod/kustomization.yaml`, which:
1. deploys everything into namespace `ex-2-06`,
2. adds the name prefix `prod-`,
3. adds the label `env: prod` to all resources (including selectors and Pod templates),
4. sets the Deployment to 3 replicas,
5. changes the `nginx` image tag to `1.28-alpine`,
6. generates a ConfigMap `web-config` with the literal `LOG_LEVEL=warn`,
7. uses a patch to add `envFrom` with that ConfigMap to the `web` container.

Apply the overlay with `kubectl apply -k`.

## Criteria (checked by `ckad check 2.06`)
- Deployment `prod-web`: 3 ready replicas, image `nginx:1.28-alpine`, label `env=prod`.
- ConfigMap `prod-web-config-<hash>` exists and is used in `envFrom`; Service `prod-web` exists.

<details>
<summary>💡 Hint</summary>

Fields: `resources`, `namespace`, `namePrefix`, `labels` (with `includeSelectors: true`), `replicas`, `images`,
`configMapGenerator`, `patches`. Preview: `kubectl kustomize answers/2.06/overlays/prod`.
Kustomize rewrites the ConfigMap name (with the hash) in references for you.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/
