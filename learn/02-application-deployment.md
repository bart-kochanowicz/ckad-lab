# 02 – Application Deployment (20%)

Scope: rolling updates and rollbacks, blue/green, canary, Helm, Kustomize.

## 1. Deployments, rolling updates, rollbacks

A Deployment → manages ReplicaSets → which manage Pods. **Every change to `spec.template`** (image, env,
args, template labels…) creates a new ReplicaSet = a new **revision**. Changing `replicas` does not create a revision.

```yaml
spec:
  replicas: 4
  minReadySeconds: 5
  revisionHistoryLimit: 10
  strategy:
    type: RollingUpdate          # or Recreate (delete everything first, then create – downtime!)
    rollingUpdate:
      maxSurge: 1                # how many Pods ABOVE replicas during the rollout (number or %)
      maxUnavailable: 0          # how many Pods may be missing (0 = zero downtime)
```

```bash
k set image deploy/web nginx=nginx:1.28-alpine          # CONTAINER name=image
k annotate deploy/web kubernetes.io/change-cause="upgrade to 1.28" --overwrite
k rollout status deploy/web
k rollout history deploy/web [--revision=3]
k rollout undo deploy/web [--to-revision=2]
k rollout pause|resume deploy/web
k rollout restart deploy/web                             # new Pods without a spec change (e.g. after a Secret changed)
k scale deploy/web --replicas=5
```

## 2. Blue/green and canary with Kubernetes primitives

A Service selects Pods by **labels** – that is the entire mechanism.

**Blue/green:** two Deployments (`version=blue`, `version=green`), the Service points at one. Switching =
changing the Service selector. Rollback = changing the selector back.

```bash
k patch svc web -p '{"spec":{"selector":{"app":"web","version":"green"}}}'
```

**Canary:** two Deployments with a **shared** label (`app=api`); the Service selects only by the shared label.
Traffic share ≈ `canary_replicas / (stable_replicas + canary_replicas)`. 1 of 5 Pods = 20%.

## 3. Helm

A chart = a package of templates + `values.yaml`. A release = an installed instance of a chart (it has revisions).

```bash
helm repo add podinfo https://stefanprodan.github.io/podinfo && helm repo update
helm search repo podinfo [--versions]
helm search hub nginx                    # Artifact Hub (needs internet access)
helm show values REPO/CHART [--version X] > values.yaml
helm install NAME REPO/CHART -n NS [--create-namespace] [--version X] [--set a.b=c] [-f values.yaml]
helm upgrade NAME REPO/CHART -n NS --reuse-values --set replicaCount=3     # or: upgrade --install
helm list [-A] [--all] [--pending]       # --all also shows failed/pending
helm status|history|get values|get manifest NAME -n NS
helm rollback NAME REVISION -n NS        # creates a NEW revision
helm uninstall NAME -n NS
helm template NAME REPO/CHART --set x=y > out.yaml                         # render without installing
helm pull REPO/CHART --untar             # download and inspect a chart locally
```

Pitfall: `helm upgrade` **without** `--reuse-values` (or `-f`) resets the values you set earlier with `--set` back to the chart defaults.

## 4. Kustomize (built into kubectl)

No templates: a **base** + **overlays** with modifications.

```yaml
# overlays/prod/kustomization.yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base                    # (old: bases:)
namespace: prod
namePrefix: prod-
labels:                           # (old: commonLabels:)
  - pairs: { env: prod }
    includeSelectors: true
replicas:
  - name: web
    count: 3
images:
  - name: nginx
    newTag: 1.28-alpine
configMapGenerator:               # the name gets a hash suffix; references update automatically
  - name: web-config
    literals: [LOG_LEVEL=warn]
patches:                          # (old: patchesStrategicMerge:, patchesJson6902:)
  - path: replicas-patch.yaml     # strategic merge
  - target: { kind: Deployment, name: web }
    patch: |-
      - op: add
        path: /spec/template/spec/containers/0/envFrom
        value: [{ configMapRef: { name: web-config } }]
```

```bash
kubectl kustomize overlays/prod          # preview (render)
kubectl apply -k overlays/prod
kubectl delete -k overlays/prod
kustomize edit fix                       # (standalone kustomize) migrate deprecated fields
```

## Exam pitfalls

- `k set image` needs the **container** name, not the Deployment name: `k get deploy web -o jsonpath='{..containers[*].name}'`.
- A Deployment's `spec.selector` is immutable – you change the template labels, not the selector.
- Helm: releases are per namespace – always pass `-n`. Cannot see a release? `helm list -A --all`.
- Kustomize: `namespace:` in a kustomization overrides the namespace of every resource.

## Self-check

1. Which Deployment changes create a new revision, and which do not?
2. `replicas: 4`, `maxSurge: 25%`, `maxUnavailable: 25%` – what is the max/min number of Pods during a rollout?
3. How do you roll Helm back to revision 2, and what number will the new revision get if the current one is 4?
4. How does `helm template` differ from `helm install --dry-run`?
5. How do you change an image tag in Kustomize without editing the base?

## Exercises
`2.01` rolling update • `2.02` blue/green • `2.03` canary • `2.04`–`2.05` Helm • `2.06` Kustomize • scenarios `S03`, `S05`

## Documentation
- https://kubernetes.io/docs/concepts/workloads/controllers/deployment/
- https://kubernetes.io/docs/concepts/workloads/management/
- https://kubernetes.io/docs/tasks/manage-kubernetes-objects/kustomization/
- https://helm.sh/docs/intro/using_helm/
- https://helm.sh/docs/helm/helm/
