# S05 – Legacy repository migration

**Type:** maintenance, multiple domains • **Namespace:** `s05-migrate` • **Time:** ~25 min • **Points:** 17

## Story
You are taking over the `inventory` service, which used to be deployed to a 1.18 cluster. Its repository (Kustomize)
was copied to `answers/S05/repo/`. On the current cluster, `kubectl apply -k answers/S05/repo/overlays/prod` fails.
The archiving operator was upgraded too – its CRD `archives.storage.ckad.io` now serves only version `v1`.

## Tasks
1. **(7 pts)** Fix the manifests in `base/` and `overlays/prod/` so they use current API versions
   (Deployment, CronJob, Ingress with `ingressClassName: traefik`, Archive `v1` – check the schema with `kubectl explain`).
2. **(3 pts)** Replace the deprecated Kustomize fields (`bases`, `patchesStrategicMerge`, `commonLabels`) with their current equivalents,
   keeping the behavior (the `part-of` label must also end up in the selectors).
3. **(5 pts)** Deploy the `prod` overlay: Deployment `inventory` must have 2 ready replicas, and
   `curl -H "Host: inventory.ckad.local" http://localhost:8080/` must return `inventory-ok`.
4. **(2 pts)** Save to `answers/S05/cronjob-removed.txt` the Kubernetes version (e.g. `1.99`) in which `batch/v1beta1` CronJob was removed.

<details>
<summary>💡 Hints</summary>

- `kubectl kustomize answers/S05/repo/overlays/prod` – renders without deploying and surfaces errors fast.
- `kustomize edit fix` (standalone `kustomize`) migrates deprecated fields automatically.
- A strategic merge patch matches its target by group/version/kind – after changing `apiVersion` in the base, fix the patch too.
- The "Deprecated API Migration Guide" in the Kubernetes docs lists the versions in which APIs were removed.
</details>
