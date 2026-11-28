#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-06
sts_ready() { jp_eq $N sts/db '{.status.readyReplicas}' 2; }
section "1.06 StatefulSet + emptyDir"
check "Service db is headless (clusterIP: None)" jp_eq $N svc/db '{.spec.clusterIP}' None
check "StatefulSet db: serviceName db, 2 replicas" jp_eq $N sts/db '{.spec.serviceName}/{.spec.replicas}' 'db/2'
check "StatefulSet db: 2 ready replicas" sts_ready
check "PVC data-db-0 Bound" jp_eq $N pvc/data-db-0 '{.status.phase}' Bound
check "PVC data-db-1 Bound" jp_eq $N pvc/data-db-1 '{.status.phase}' Bound
check "Pod cache: emptyDir medium Memory" jp_eq $N pod/cache '{.spec.volumes[?(@.name=="scratch")].emptyDir.medium}' Memory
check "Pod cache: sizeLimit 64Mi" jp_eq $N pod/cache '{.spec.volumes[?(@.name=="scratch")].emptyDir.sizeLimit}' 64Mi
check "Pod cache is Ready" pod_ready $N cache
summary
