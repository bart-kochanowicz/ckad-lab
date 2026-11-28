#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-04
SA=system:serviceaccount:$N:pod-reader
no_token_vol() {
  p="$(kubectl -n $N get pods -l app=batch -o jsonpath='{.items[0].metadata.name}')"
  [ -n "$p" ] && ! kubectl -n $N get pod "$p" -o jsonpath='{.spec.containers[0].volumeMounts[*].mountPath}' | grep -q serviceaccount
}
monitor_ok() { jp_eq $N deploy/monitor '{.spec.template.spec.serviceAccountName}' pod-reader && deploy_ready $N monitor 1; }
batch_ok() { jp_eq $N deploy/batch '{.spec.template.spec.serviceAccountName}' no-api && deploy_ready $N batch && no_token_vol; }
section "4.04 ServiceAccount and RBAC"
check "ServiceAccount pod-reader exists" exists $N sa/pod-reader
check "pod-reader: list pods" can_i $N $SA list pods
check "pod-reader: watch pods" can_i $N $SA watch pods
check "pod-reader: get pods/log" can_i $N $SA get pods/log
check "pod-reader: CANNOT delete pods" cannot_i $N $SA delete pods
check "pod-reader: CANNOT list secrets" cannot_i $N $SA list secrets
check "RoleBinding pod-reader-binding → Role read-pods" jp_eq $N rolebinding/pod-reader-binding '{.roleRef.kind}/{.roleRef.name}' 'Role/read-pods'
check "monitor: serviceAccountName pod-reader and ready" monitor_ok
check "SA no-api: automountServiceAccountToken=false" jp_eq $N sa/no-api '{.automountServiceAccountToken}' false
check "batch: uses no-api and has no token in the Pod" batch_ok
check "token.txt contains a JWT" file_has "$CKAD_ANSWERS/4.04/token.txt" '^eyJ'
summary
