#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-07
compliant_ready() {
  P='{.spec.template.spec.securityContext'
  C='{.spec.template.spec.containers[0].securityContext'
  jp_match $N deploy/legacy "$P.runAsNonRoot}$C.runAsNonRoot}" true || return 1
  jp_match $N deploy/legacy "$P.seccompProfile.type}$C.seccompProfile.type}" RuntimeDefault || return 1
  jp_eq $N deploy/legacy "$C.allowPrivilegeEscalation}" false || return 1
  jp_eq $N deploy/legacy "$C.capabilities.drop[*]}" ALL || return 1
  # rollout finished = the new Pods passed admission with the restricted profile
  r="$(jp $N deploy/legacy '{.spec.replicas}')"
  jp_eq $N deploy/legacy '{.status.updatedReplicas}/{.status.readyReplicas}/{.status.replicas}' "$r/$r/$r"
}
section "4.07 Pod Security Admission"
check "label enforce=restricted" jp_eq - ns/$N '{.metadata.labels.pod-security\.kubernetes\.io/enforce}' restricted
check "label warn=restricted" jp_eq - ns/$N '{.metadata.labels.pod-security\.kubernetes\.io/warn}' restricted
check "rejected.txt contains 'violates PodSecurity'" file_has "$CKAD_ANSWERS/4.07/rejected.txt" 'violates PodSecurity'
check -p 3 "legacy: compliant with restricted and ready" compliant_ready
summary
