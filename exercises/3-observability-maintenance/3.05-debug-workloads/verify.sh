#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-05
section "3.05 Debugging workloads"
check "frontend: image nginx:1.27-alpine" jp_eq $N deploy/frontend '{.spec.template.spec.containers[0].image}' nginx:1.27-alpine
check "frontend: ready" deploy_ready $N frontend
check "backend: DB_HOST from ConfigMap backend-cfg" jp_eq $N deploy/backend '{.spec.template.spec.containers[0].env[?(@.name=="DB_HOST")].valueFrom.configMapKeyRef.name}' backend-cfg
check "backend: ready" deploy_ready $N backend
check "worker: memory limit 128Mi" jp_eq $N deploy/worker '{.spec.template.spec.containers[0].resources.limits.memory}' 128Mi
check "worker: ready" deploy_ready $N worker
check "worker-reason.txt = OOMKilled" file_eq "$CKAD_ANSWERS/3.05/worker-reason.txt" OOMKilled
summary
