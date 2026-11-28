#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s02-shop
secret_untouched() { [ "$(kubectl -n $N get secret cart-secrets -o jsonpath='{.data}')" = '{"redis-password":"czNjcjN0"}' ]; }
all_ready() { for d in $(kubectl -n $N get deploy -o name); do deploy_ready $N "${d#*/}" || return 1; done; }
section "S02 INC-101 shop.ckad.local"
check -p 2 "catalog: 2 ready replicas" deploy_ready $N catalog 2
check "Service catalog selects the catalog Pods" jp_eq $N svc/catalog '{.spec.selector.app}' catalog
check -p 3 "shop.ckad.local returns podinfo" ingress_ok shop.ckad.local / hostname
section "S02 INC-102 cart"
check -p 2 "cart: ready" deploy_ready $N cart 1
check "Secret cart-secrets unchanged" secret_untouched
check "cart-error.txt = CreateContainerConfigError" file_eq "$CKAD_ANSWERS/S02/cart-error.txt" CreateContainerConfigError
section "S02 INC-103 checkout"
check "quota pods = 10" jp_eq $N quota/pods-quota '{.spec.hard.pods}' 10
check -p 3 "checkout: 3 ready replicas" deploy_ready $N checkout 3
section "S02 Overall"
check -p 2 "every Deployment has all replicas ready" all_ready
summary
