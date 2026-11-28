#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-01
M="$CKAD_ANSWERS/3.01/manifests"
kubectl api-resources | grep -Ei 'ingresses|cronjobs|horizontalpod|poddisruption'

cat > "$M/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-app
spec:
  replicas: 2
  selector:                 # required in apps/v1
    matchLabels:
      app: legacy-app
  template:
    metadata:
      labels:
        app: legacy-app
    spec:
      containers:
      - name: app
        image: nginx:1.27-alpine
EOF
sed 's#apiVersion: batch/v1beta1#apiVersion: batch/v1#' "$M/cronjob.yaml" > "$M/cronjob.yaml.new" && mv "$M/cronjob.yaml.new" "$M/cronjob.yaml"
sed 's#apiVersion: autoscaling/v2beta2#apiVersion: autoscaling/v2#' "$M/hpa.yaml" > "$M/hpa.yaml.new" && mv "$M/hpa.yaml.new" "$M/hpa.yaml"
sed 's#apiVersion: policy/v1beta1#apiVersion: policy/v1#' "$M/pdb.yaml" > "$M/pdb.yaml.new" && mv "$M/pdb.yaml.new" "$M/pdb.yaml"
cat > "$M/ingress.yaml" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: legacy
spec:
  ingressClassName: traefik
  rules:
  - host: legacy.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: legacy-app
            port:
              number: 80
EOF
kubectl -n $N apply -f "$M/"
kubectl -n $N expose deploy legacy-app --port=80
echo "networking.k8s.io/v1" > "$CKAD_ANSWERS/3.01/ingress-api.txt"
kubectl -n $N rollout status deploy/legacy-app --timeout=90s
