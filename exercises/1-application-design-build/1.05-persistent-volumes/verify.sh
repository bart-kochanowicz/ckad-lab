#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-05
file_ok() { kubectl -n $N exec writer -- cat /data/out.txt | grep -q .; }
mount_ok() { jp_eq $N pod/writer '{.spec.volumes[?(@.persistentVolumeClaim.claimName=="data")].name}' "$(jp $N pod/writer '{.spec.containers[0].volumeMounts[?(@.mountPath=="/data")].name}')"; }
section "1.05 PV / PVC"
check "PV ex105-pv: 1Gi, RWO" jp_eq - pv/ex105-pv '{.spec.capacity.storage}/{.spec.accessModes[0]}' '1Gi/ReadWriteOnce'
check "PV ex105-pv: hostPath /tmp/ex105, storageClassName manual" jp_eq - pv/ex105-pv '{.spec.hostPath.path}/{.spec.storageClassName}' '/tmp/ex105/manual'
check "PV ex105-pv: reclaimPolicy Retain" jp_eq - pv/ex105-pv '{.spec.persistentVolumeReclaimPolicy}' Retain
check "PVC data: Bound to ex105-pv" jp_eq $N pvc/data '{.status.phase}/{.spec.volumeName}' 'Bound/ex105-pv'
check "Pod writer mounts PVC data at /data" mount_ok
check "Pod writer is Ready" pod_ready $N writer
check "file /data/out.txt exists" file_ok
summary
