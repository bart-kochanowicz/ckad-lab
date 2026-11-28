#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-04
A="$CKAD_ANSWERS/3.04"
echo "waiting for metrics and for the worker to restart..."
until kubectl -n $N top pod --no-headers >/dev/null 2>&1 && \
      [ "$(kubectl -n $N get pod worker -o jsonpath='{.status.containerStatuses[0].restartCount}')" -ge 1 ]; do sleep 5; done
sleep 15
kubectl -n $N top pod --sort-by=cpu
kubectl -n $N top pod --sort-by=cpu --no-headers | head -1 | awk '{print $1}' > "$A/top-pod.txt"
kubectl -n $N logs worker --previous > "$A/worker-previous.log"
kubectl -n $N logs multi -c audit > "$A/audit.log"
kubectl top node > "$A/nodes.txt"
kubectl -n $N get events --sort-by=.metadata.creationTimestamp > "$A/events.txt"
