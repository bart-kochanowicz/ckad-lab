#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-08
A=system:serviceaccount:$N:alpha
section "4.08 RBAC analysis"
check "sa.txt = gamma" file_eq "$CKAD_ANSWERS/4.08/sa.txt" gamma
check "beta-pods.txt = yes" file_eq "$CKAD_ANSWERS/4.08/beta-pods.txt" yes
check "alpha: get secrets" can_i $N $A get secrets
check "alpha: list secrets" can_i $N $A list secrets
check "alpha: CANNOT create secrets" cannot_i $N $A create secrets
check "alpha: CANNOT delete secrets" cannot_i $N $A delete secrets
check "RoleBinding secret-reader-alpha → Role secret-reader" jp_eq $N rolebinding/secret-reader-alpha '{.roleRef.kind}/{.roleRef.name}' 'Role/secret-reader'
check "Role ops unchanged (still create/delete)" jp_eq $N role/ops '{.rules[0].verbs[*]}' 'get list create delete'
check "reporter is ready" deploy_ready $N reporter 1
summary
