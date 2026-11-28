#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-04
rel() { helm list -n $N -f '^web$' -o json 2>/dev/null | grep -q "\"$1\":\"$2\""; }
msg_ok() { jp_eq $N deploy/web-podinfo '{.spec.template.spec.containers[0].env[?(@.name=="PODINFO_UI_MESSAGE")].value}' 'Hello CKAD'; }
section "2.04 Helm"
check "release web: status deployed" rel status deployed
check "release web: chart podinfo-6.7.1" rel chart podinfo-6.7.1
check "release web: revision 3 (install, upgrade, rollback)" rel revision 3
check "Deployment web-podinfo: 2 ready replicas (state of revision 1)" deploy_ready $N web-podinfo 2
check "PODINFO_UI_MESSAGE=Hello CKAD" msg_ok
check "answers/2.04/values.yaml contains 'Hello CKAD'" file_has "$CKAD_ANSWERS/2.04/values.yaml" 'Hello CKAD'
summary
