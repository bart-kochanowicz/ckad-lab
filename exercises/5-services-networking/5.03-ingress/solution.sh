#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-03
kubectl -n $N create ingress shop --class=traefik \
  --rule="shop.ckad.local/*=shop-web:80" \
  --rule="shop.ckad.local/api*=shop-api:8080"
kubectl -n $N describe ingress legacy            # class nginx (does not exist) + backend shop-old:80 (not found)
kubectl get ingressclass
kubectl -n $N patch ingress legacy --type=json -p '[
  {"op":"replace","path":"/spec/ingressClassName","value":"traefik"},
  {"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/name","value":"shop-web"}
]'
sleep 3
curl -s -H "Host: shop.ckad.local" http://localhost:8080/api/orders
