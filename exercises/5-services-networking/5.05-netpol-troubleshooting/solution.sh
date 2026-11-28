#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-05
kubectl -n $N describe netpol api-ingress client-egress
kubectl -n $N get pods --show-labels
# api-ingress only lets role=client into app=api Pods; client-egress lets role=client go out to app=api
kubectl -n $N patch deploy client -p '{"spec":{"template":{"metadata":{"labels":{"role":"client"}}}}}'
kubectl -n $N patch deploy api -p '{"spec":{"template":{"metadata":{"labels":{"app":"api"}}}}}'
kubectl -n $N rollout status deploy/client --timeout=60s
kubectl -n $N rollout status deploy/api --timeout=60s
sleep 3
kubectl -n $N exec deploy/client -- wget -qO- -T 3 http://api
