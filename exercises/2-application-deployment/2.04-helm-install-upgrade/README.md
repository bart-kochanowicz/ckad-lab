# 2.04 Helm: repository, install, upgrade, rollback

**Domain:** Application Deployment • **Namespace:** `ex-2-04` • **Time:** ~10 min

## Task
1. Add the Helm repository `podinfo` at `https://stefanprodan.github.io/podinfo`.
2. Install release **`web`** from chart `podinfo/podinfo` version **6.7.1** into namespace `ex-2-04`
   with the values `replicaCount=2`, `ui.message="Hello CKAD"`.
3. Upgrade the release to `replicaCount=3`, **keeping** the other values you set.
4. Roll the release back to revision **1**.
5. Save the user-supplied values currently in effect for the release to `answers/2.04/values.yaml`.

## Criteria (checked by `ckad check 2.04`)
- Release `web` has status `deployed`, chart `podinfo-6.7.1`, revision 3.
- Deployment `web-podinfo` has 2 ready replicas and `PODINFO_UI_MESSAGE=Hello CKAD`.
- `values.yaml` contains `Hello CKAD`.

<details>
<summary>💡 Hint</summary>

`helm repo add|update`, `helm search repo podinfo --versions`, `helm install NAME CHART --version X -n NS --set a=b`,
`helm upgrade ... --reuse-values`, `helm history`, `helm rollback NAME REVISION -n NS`, `helm get values NAME -n NS`.
A rollback creates a **new** revision.
</details>

## Documentation
- https://helm.sh/docs/intro/using_helm/
- https://helm.sh/docs/helm/helm_rollback/
