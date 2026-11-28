#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-03
section "5.03 Ingress"
check "Ingress shop: ingressClassName traefik, host shop.ckad.local" jp_eq $N ingress/shop '{.spec.ingressClassName}/{.spec.rules[0].host}' 'traefik/shop.ckad.local'
check "shop.ckad.local/ → WEB" ingress_ok shop.ckad.local / '^WEB'
check "shop.ckad.local/api → API" ingress_ok shop.ckad.local /api '^API'
check "shop.ckad.local/api/orders → API (Prefix)" ingress_ok shop.ckad.local /api/orders '^API'
check "Ingress legacy → shop-web:80" jp_eq $N ingress/legacy '{.spec.rules[0].http.paths[0].backend.service.name}:{.spec.rules[0].http.paths[0].backend.service.port.number}' 'shop-web:80'
check "legacy.ckad.local/ → WEB" ingress_ok legacy.ckad.local / '^WEB'
check "Ingress legacy has ingressClassName traefik" jp_eq $N ingress/legacy '{.spec.ingressClassName}' traefik
summary
