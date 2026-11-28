# 1.06 StatefulSet with volumeClaimTemplates and ephemeral volumes

**Domain:** Application Design and Build • **Namespace:** `ex-1-06` • **Time:** ~10 min

## Task
1. Create a **headless Service** `db` (port 80, selector `app=db`).
2. Create a **StatefulSet** `db` (2 replicas, `nginx:1.27-alpine`, `serviceName: db`) with
   `volumeClaimTemplates` named `data` (100Mi, `ReadWriteOnce`, StorageClass `standard`)
   mounted at `/usr/share/nginx/html`.
3. Create Pod **`cache`** (`busybox:1.36`, `sleep 3600`) with an `emptyDir` volume named `scratch`
   stored **in RAM** with a size limit of **64Mi**, mounted at `/cache`.

## Criteria (checked by `ckad check 1.06`)
- Service `db` has `clusterIP: None`.
- The StatefulSet has 2 ready replicas; PVCs `data-db-0` and `data-db-1` exist and are `Bound`.
- Pod `cache` has an emptyDir with `medium: Memory`, `sizeLimit: 64Mi` and is running.

<details>
<summary>💡 Hint</summary>

- Headless: `k create service clusterip db --clusterip=None --tcp=80:80` (the selector `app=db` is set automatically).
- StatefulSet Pods have stable names `db-0`, `db-1` and DNS names like `db-0.db.ex-1-06.svc.cluster.local`.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/workloads/controllers/statefulset/
- https://kubernetes.io/docs/concepts/storage/ephemeral-volumes/
