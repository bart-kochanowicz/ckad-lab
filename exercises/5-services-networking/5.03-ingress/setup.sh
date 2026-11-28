#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-03
ns_fresh $N
kubectl -n $N create deployment shop-web --image=hashicorp/http-echo:1.0 -- /http-echo -text=WEB -listen=:5678 >/dev/null
kubectl -n $N create deployment shop-api --image=hashicorp/http-echo:1.0 -- /http-echo -text=API -listen=:5678 >/dev/null
kubectl -n $N expose deployment shop-web --port=80 --target-port=5678 >/dev/null
kubectl -n $N expose deployment shop-api --port=8080 --target-port=5678 >/dev/null
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: legacy
spec:
  ingressClassName: nginx        # left over from the retired ingress-nginx controller
  rules:
  - host: legacy.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: shop-old
            port:
              number: 80
EOF
wait_deploy $N shop-web
wait_deploy $N shop-api
