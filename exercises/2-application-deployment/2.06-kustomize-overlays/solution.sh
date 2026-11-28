#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

A="$CKAD_ANSWERS/2.06"
mkdir -p "$A/overlays/prod"
cat > "$A/overlays/prod/kustomization.yaml" <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
  - ../../base
namespace: ex-2-06
namePrefix: prod-
labels:
  - pairs:
      env: prod
    includeSelectors: true
    includeTemplates: true
replicas:
  - name: web
    count: 3
images:
  - name: nginx
    newTag: 1.28-alpine
configMapGenerator:
  - name: web-config
    literals:
      - LOG_LEVEL=warn
patches:
  - target:
      kind: Deployment
      name: web
    patch: |-
      - op: add
        path: /spec/template/spec/containers/0/envFrom
        value:
          - configMapRef:
              name: web-config
EOF
kubectl kustomize "$A/overlays/prod"
kubectl apply -k "$A/overlays/prod"
kubectl -n ex-2-06 rollout status deploy/prod-web --timeout=120s
