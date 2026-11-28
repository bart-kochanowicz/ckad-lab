# 2.05 Helm: inspect releases, values file, template, uninstall

**Domain:** Application Deployment • **Namespace:** `ex-2-05` • **Time:** ~10 min

## Context
Someone installed a few Helm releases in namespace `ex-2-05`. The `podinfo` repository
(`https://stefanprodan.github.io/podinfo`) may not be added on your machine yet.

## Task
1. Save the **chart version** of release `frontend` (just the number, e.g. `1.2.3`) to `answers/2.05/chart-version.txt`.
2. Create a values file `answers/2.05/values.yaml` with `replicaCount: 2` and a container memory limit of
   `128Mi` (`resources.limits.memory`), then upgrade `frontend` to chart `podinfo/podinfo` version **6.7.1**
   using that file.
3. Uninstall release `legacy`.
4. **Without installing anything**, render the manifests of chart `podinfo/podinfo` 6.7.1 with `replicaCount=5`
   to the file `answers/2.05/rendered.yaml`.

## Criteria (checked by `ckad check 2.05`)
- `chart-version.txt` contains the correct version.
- `frontend`: chart `podinfo-6.7.1`, its Deployment has 2 ready replicas and a 128Mi memory limit.
- Release `legacy` does not exist; `rendered.yaml` contains a Deployment with `replicas: 5`.

<details>
<summary>💡 Hint</summary>

`helm list -n NS` (CHART column), `helm list -A` finds releases in all namespaces,
`helm show values CHART --version X`, `helm upgrade NAME CHART -f file.yaml`, `helm template NAME CHART --set ...`.
</details>

## Documentation
- https://helm.sh/docs/helm/helm_list/
- https://helm.sh/docs/helm/helm_template/
- https://helm.sh/docs/chart_template_guide/values_files/
