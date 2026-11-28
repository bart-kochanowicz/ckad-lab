#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-03
L='{.spec.limits[?(@.type=="Container")]'
light_req() {
  r="$(kubectl -n $N get pods -l app=light -o jsonpath='{range .items[*]}{.spec.containers[0].resources.requests.cpu}{"\n"}{end}')"
  [ "$(printf '%s\n' "$r" | grep -c '^100m$')" -ge 2 ]
}
section "4.03 Resources and quota"
check "LimitRange defaults: default limit 200m/256Mi" jp_eq $N limitrange/defaults "$L.default.cpu}/$L.default.memory}" '200m/256Mi'
check "LimitRange defaults: defaultRequest 100m/128Mi" jp_eq $N limitrange/defaults "$L.defaultRequest.cpu}/$L.defaultRequest.memory}" '100m/128Mi'
check "heavy: requests 500m/512Mi" jp_eq $N pod/heavy '{.spec.containers[0].resources.requests.cpu}/{.spec.containers[0].resources.requests.memory}' '500m/512Mi'
check "heavy: limits 1/1Gi" jp_eq $N pod/heavy '{.spec.containers[0].resources.limits.cpu}/{.spec.containers[0].resources.limits.memory}' '1/1Gi'
check "heavy is Ready" pod_ready $N heavy
check "light: 2 ready replicas" deploy_ready $N light 2
check "the light Pods got request cpu 100m from the LimitRange" light_req
check "quota-used.txt = 700m" file_eq "$CKAD_ANSWERS/4.03/quota-used.txt" 700m
check "qos.txt = Burstable" file_eq "$CKAD_ANSWERS/4.03/qos.txt" Burstable
summary
