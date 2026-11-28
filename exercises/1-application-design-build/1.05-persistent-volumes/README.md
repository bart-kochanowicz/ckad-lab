# 1.05 PersistentVolume, PersistentVolumeClaim and mounting in a Pod

**Domain:** Application Design and Build • **Namespace:** `ex-1-05` • **Time:** ~8 min

## Task
1. Create **PersistentVolume** `ex105-pv`: capacity `1Gi`, access mode `ReadWriteOnce`,
   `hostPath` `/tmp/ex105`, `storageClassName: manual`, `persistentVolumeReclaimPolicy: Retain`.
2. Create **PersistentVolumeClaim** `data` in `ex-1-05`: `500Mi`, `ReadWriteOnce`, `storageClassName: manual`.
   Make sure it is bound to `ex105-pv`.
3. Create Pod **`writer`** (`busybox:1.36`) that mounts the `data` claim at `/data`
   and runs `sh -c 'date > /data/out.txt; sleep 3600'`.

## Criteria (checked by `ckad check 1.05`)
- The PV has the required parameters, the PVC is `Bound` to `ex105-pv`.
- Pod `writer` is running and the file `/data/out.txt` exists on the volume.

<details>
<summary>💡 Hint</summary>

There is no `kubectl create` generator for PV/PVC – copy the YAML from the docs page
"Configure a Pod to Use a PersistentVolume for Storage" and change the values.
A PVC binds to a PV when `storageClassName` and `accessModes` match and the PV capacity is ≥ the request.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/
- https://kubernetes.io/docs/concepts/storage/persistent-volumes/
