#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-01
kubectl -n $N patch deploy web -p '{"spec":{"strategy":{"type":"RollingUpdate","rollingUpdate":{"maxSurge":1,"maxUnavailable":0}}}}'
kubectl -n $N set image deploy/web nginx=nginx:1.28-alpine
kubectl -n $N annotate deploy/web kubernetes.io/change-cause="upgrade to 1.28" --overwrite
kubectl -n $N rollout status deploy/web --timeout=120s

kubectl -n $N set image deploy/web nginx=nginx:9.99-broken
kubectl -n $N annotate deploy/web kubernetes.io/change-cause="broken release" --overwrite
sleep 5
kubectl -n $N get pods          # new Pod: ErrImagePull, the old 4 keep Running (maxUnavailable=0)

kubectl -n $N rollout undo deploy/web
kubectl -n $N rollout status deploy/web --timeout=120s
kubectl -n $N rollout history deploy/web > "$CKAD_ANSWERS/2.01/history.txt"
cat "$CKAD_ANSWERS/2.01/history.txt"
