#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-03
C='{.spec.template.spec.containers[0]'
section "3.03 Debugging probes"
check "livenessProbe on port 9898" jp_eq $N deploy/shop "$C.livenessProbe.httpGet.port}" 9898
check "readinessProbe on /readyz" jp_eq $N deploy/shop "$C.readinessProbe.httpGet.path}" /readyz
check -p 2 "Deployment shop: 3 ready replicas" deploy_ready $N shop 3
check "Service shop responds" http_ok ckad-tools "" "http://shop.$N" 'hostname'
check "reason.txt = Completed" file_eq "$CKAD_ANSWERS/3.03/reason.txt" Completed
summary
