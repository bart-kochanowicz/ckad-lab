#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s02-shop
kubectl -n $N get pods
kubectl -n $N get pods -l app=cart -o jsonpath='{.items[0].status.containerStatuses[0].state.waiting.reason}' > "$CKAD_ANSWERS/S02/cart-error.txt"
# INC-103 first: the quota also blocks surge Pods during rolling-update fixes
kubectl -n $N describe quota pods-quota
kubectl -n $N patch quota pods-quota -p '{"spec":{"hard":{"pods":"10"}}}'
# INC-101: wrong readiness port, typo in the Service selector, wrong Service port in the Ingress
kubectl -n $N patch deploy catalog --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/port","value":9898}]'
kubectl -n $N patch svc catalog -p '{"spec":{"selector":{"app":"catalog"}}}'
kubectl -n $N patch ingress shop --type=json -p '[{"op":"replace","path":"/spec/rules/0/http/paths/0/backend/service/port/number","value":80}]'
# INC-102: the Secret key is redis-password, not REDIS_PASSWORD
kubectl -n $N get secret cart-secrets -o jsonpath='{.data}'; echo
kubectl -n $N patch deploy cart --type=json -p '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/secretKeyRef/key","value":"redis-password"}]'
for d in catalog cart checkout; do kubectl -n $N rollout status deploy/$d --timeout=120s; done
curl -s -H "Host: shop.ckad.local" http://localhost:8080/ | head -5
