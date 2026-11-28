#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-08
kubectl -n $N get rolebindings -o wide
for sa in alpha beta gamma; do
  printf '%s delete secrets: ' $sa; kubectl auth can-i delete secrets -n $N --as=system:serviceaccount:$N:$sa
done
echo gamma > "$CKAD_ANSWERS/4.08/sa.txt"
kubectl auth can-i list pods -n $N --as=system:serviceaccount:$N:beta > "$CKAD_ANSWERS/4.08/beta-pods.txt"
kubectl -n $N create role secret-reader --verb=get,list --resource=secrets
kubectl -n $N create rolebinding secret-reader-alpha --role=secret-reader --serviceaccount=$N:alpha
kubectl -n $N rollout status deploy/reporter --timeout=60s
