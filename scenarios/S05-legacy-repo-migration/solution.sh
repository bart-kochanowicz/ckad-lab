#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

R="$CKAD_ANSWERS/S05/repo"
cat > "$R/base/kustomization.yaml" <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
labels:
  - pairs:
      app.kubernetes.io/part-of: inventory
    includeSelectors: true
resources:
  - deployment.yaml
  - service.yaml
  - cronjob.yaml
  - ingress.yaml
  - archive.yaml
EOF
cat > "$R/base/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inventory
spec:
  replicas: 1
  selector:
    matchLabels:
      app: inventory
  template:
    metadata:
      labels:
        app: inventory
    spec:
      containers:
        - name: inventory
          image: hashicorp/http-echo:1.0
          args: ["-text=inventory-ok", "-listen=:5678"]
EOF
sed 's#batch/v1beta1#batch/v1#' "$R/base/cronjob.yaml" > "$R/base/cronjob.yaml.new" && mv "$R/base/cronjob.yaml.new" "$R/base/cronjob.yaml"
cat > "$R/base/ingress.yaml" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: inventory
spec:
  ingressClassName: traefik
  rules:
    - host: inventory.ckad.local
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: inventory
                port:
                  number: 80
EOF
kubectl explain archive.spec
cat > "$R/base/archive.yaml" <<'EOF'
apiVersion: storage.ckad.io/v1
kind: Archive
metadata:
  name: weekly
spec:
  source: inventory-db
  retention: 30
EOF
cat > "$R/overlays/prod/kustomization.yaml" <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
namespace: s05-migrate
patches:
  - path: replicas.yaml
EOF
sed 's#extensions/v1beta1#apps/v1#' "$R/overlays/prod/replicas.yaml" > "$R/overlays/prod/r.new" && mv "$R/overlays/prod/r.new" "$R/overlays/prod/replicas.yaml"
kubectl kustomize "$R/overlays/prod"
kubectl apply -k "$R/overlays/prod"
echo 1.25 > "$CKAD_ANSWERS/S05/cronjob-removed.txt"
kubectl -n s05-migrate rollout status deploy/inventory --timeout=90s
sleep 3
