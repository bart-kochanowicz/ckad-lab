#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-04
B="http://backend.$N"
DB="http://db.$N"
section "5.04 NetworkPolicy"
check "policy default-deny-ingress: all Pods, type Ingress" jp_eq $N netpol/default-deny-ingress '{.spec.podSelector}|{.spec.policyTypes[*]}' '{}|Ingress'
check "frontend → backend: allowed" http_ok $N "app=frontend" "$B" backend
check "unlabeled Pod → backend: blocked" http_blocked $N "" "$B"
check "frontend → db: blocked" http_blocked $N "app=frontend" "$DB"
check "backend → db: allowed" http_ok $N "app=backend" "$DB" db
check "monitoring (ex-5-04-mon) → backend: allowed" http_ok ex-5-04-mon "" "$B" backend
check "other namespace (ckad-tools) → backend: blocked" http_blocked ckad-tools "" "$B"
summary
