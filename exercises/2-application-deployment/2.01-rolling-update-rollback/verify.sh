#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-01
rs_count() { [ "$(kubectl -n $N get rs -l app=web --no-headers | wc -l | tr -d ' ')" -ge 3 ]; }
section "2.01 Rolling update"
check "strategy RollingUpdate maxSurge=1 maxUnavailable=0" jp_eq $N deploy/web '{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}' '1/0'
check "image after rollback: nginx:1.28-alpine" jp_eq $N deploy/web '{.spec.template.spec.containers[0].image}' nginx:1.28-alpine
check "4 ready replicas" deploy_ready $N web 4
check "at least 3 revisions (ReplicaSets)" rs_count
check "answers/2.01/history.txt contains 'upgrade to 1.28'" file_has "$CKAD_ANSWERS/2.01/history.txt" 'upgrade to 1.28'
summary
