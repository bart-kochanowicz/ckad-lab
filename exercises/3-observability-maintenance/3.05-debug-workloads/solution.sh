#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-05
until kubectl -n $N get pods -l app=worker -o jsonpath='{.items[0].status.containerStatuses[0].lastState.terminated.reason}' | grep -q .; do sleep 3; done
kubectl -n $N get pods
# frontend: ImagePullBackOff (typo in the tag)
kubectl -n $N set image deploy/frontend nginx=nginx:1.27-alpine
# backend: CreateContainerConfigError – ConfigMap "backend-config" does not exist, "backend-cfg" does
kubectl -n $N get cm
kubectl -n $N patch deploy backend --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/name","value":"backend-cfg"}]'
# worker: OOMKilled (lastState.terminated.reason)
kubectl -n $N get pods -l app=worker -o jsonpath='{.items[0].status.containerStatuses[0].lastState.terminated.reason}' > "$CKAD_ANSWERS/3.05/worker-reason.txt"
kubectl -n $N set resources deploy/worker --limits=memory=128Mi
for d in frontend backend worker; do kubectl -n $N rollout status deploy/$d --timeout=120s; done
