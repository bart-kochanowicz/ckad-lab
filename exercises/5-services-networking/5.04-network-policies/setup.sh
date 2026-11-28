#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-04
ns_fresh $N ex-5-04-mon
kubectl label ns ex-5-04-mon team=monitoring --overwrite >/dev/null
for app in backend db; do
  kubectl -n $N create deployment $app --image=hashicorp/http-echo:1.0 -- /http-echo -text=$app -listen=:5678 >/dev/null
  kubectl -n $N expose deployment $app --port=80 --target-port=5678 >/dev/null
done
kubectl -n $N create deployment frontend --image=busybox:1.36 -- sleep infinity >/dev/null
wait_deploy $N backend; wait_deploy $N db; wait_deploy $N frontend
