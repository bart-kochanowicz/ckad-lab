#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-06
kubectl get crd
kubectl api-resources --api-group=stable.ckad.io -o name > "$CKAD_ANSWERS/4.06/crd.txt"
kubectl explain backup.spec
kubectl -n $N apply -f - <<'EOF'
apiVersion: stable.ckad.io/v1
kind: Backup
metadata:
  name: daily
spec:
  schedule: "0 2 * * *"
  target: data-pvc
  retentionDays: 7
EOF
kubectl -n $N apply -f - <<'EOF' || echo "rejected – as expected"
apiVersion: stable.ckad.io/v1
kind: Backup
metadata:
  name: invalid
spec:
  schedule: "* * * * *"
  target: x
  retentionDays: 0
EOF
kubectl apply -f - <<'EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: websites.web.ckad.io      # <plural>.<group>
spec:
  group: web.ckad.io
  scope: Namespaced
  names:
    plural: websites
    singular: website
    kind: Website
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: ["domain"]
            properties:
              domain:
                type: string
EOF
kubectl wait --for=condition=Established crd/websites.web.ckad.io --timeout=30s
kubectl -n $N apply -f - <<'EOF'
apiVersion: web.ckad.io/v1
kind: Website
metadata:
  name: blog
spec:
  domain: blog.ckad.local
EOF
