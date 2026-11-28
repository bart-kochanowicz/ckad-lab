#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-09
rejects6() { kubectl -n $N create deployment toomany --image=nginx:1.27-alpine --replicas=6 --dry-run=server 2>&1 | grep -q 'max 5 replicas'; }
section "4.09 ValidatingAdmissionPolicy"
check "policy max-replicas: expression replicas <= 5" jp_match - validatingadmissionpolicy/max-replicas '{.spec.validations[*].expression}' 'replicas *<= *5'
check "policy applies to deployments" jp_match - validatingadmissionpolicy/max-replicas '{.spec.matchConstraints.resourceRules[*].resources[*]}' 'deployments'
check "binding max-replicas-binding: Deny" jp_match - validatingadmissionpolicybinding/max-replicas-binding '{.spec.validationActions[*]}' 'Deny'
check "binding selects ckad-vap=enabled" jp_eq - validatingadmissionpolicybinding/max-replicas-binding '{.spec.matchResources.namespaceSelector.matchLabels.ckad-vap}' enabled
check "namespace ex-4-09 is labeled ckad-vap=enabled" jp_eq - ns/$N '{.metadata.labels.ckad-vap}' enabled
check -p 2 "a Deployment with 6 replicas is rejected" rejects6
check "Deployment ok: 3 replicas" jp_eq $N deploy/ok '{.spec.replicas}' 3
summary
