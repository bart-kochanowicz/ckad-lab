#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-03
# diagnosis
until kubectl -n $N get pods -l app=shop -o jsonpath='{.items[*].status.containerStatuses[0].lastState.terminated.reason}' | grep -q .; do sleep 3; done
kubectl -n $N get pods -l app=shop
kubectl -n $N describe pod -l app=shop | grep -E 'probe failed' | head -4
kubectl -n $N get pods -l app=shop -o jsonpath='{.items[0].status.containerStatuses[0].lastState.terminated.reason}' > "$CKAD_ANSWERS/3.03/reason.txt"
# the liveness probe hit the wrong port 9999 => the kubelet sent SIGTERM; podinfo shuts down gracefully (exit 0),
# so reason = Completed (not Error/OOMKilled). Readiness: wrong path /ready => no endpoints.
kubectl -n $N patch deploy shop --type=json -p '[
  {"op":"replace","path":"/spec/template/spec/containers/0/livenessProbe/httpGet/port","value":9898},
  {"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/path","value":"/readyz"}
]'
kubectl -n $N rollout status deploy/shop --timeout=120s
