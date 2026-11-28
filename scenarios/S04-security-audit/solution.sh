#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s04-secure
# A1
kubectl -n $N create secret generic legacy-api-db --from-literal=db-password="$(kubectl -n $N get deploy legacy-api -o jsonpath='{.spec.template.spec.containers[0].env[?(@.name=="DB_PASSWORD")].value}')"
# A2
kubectl -n $N delete rolebinding legacy-api-edit
kubectl -n $N create role configmap-reader --verb=get,list --resource=configmaps
kubectl -n $N create rolebinding legacy-api-configmaps --role=configmap-reader --serviceaccount=$N:legacy-api
# A1 + A3 + A4: replacing the whole template is clearer than many patches
kubectl -n $N apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: { name: legacy-api }
spec:
  replicas: 2
  selector:
    matchLabels: { app: legacy-api }
  template:
    metadata:
      labels: { app: legacy-api }
    spec:
      serviceAccountName: legacy-api
      securityContext:
        runAsNonRoot: true
        seccompProfile: { type: RuntimeDefault }
      containers:
      - name: api
        image: nginxinc/nginx-unprivileged:1.27-alpine
        ports:
        - containerPort: 8080
        securityContext:
          allowPrivilegeEscalation: false
          readOnlyRootFilesystem: true
          capabilities: { drop: ["ALL"] }
        volumeMounts:
        - { name: db, mountPath: /etc/secrets, readOnly: true }
        - { name: tmp, mountPath: /tmp }
      volumes:
      - name: db
        secret:
          secretName: legacy-api-db
      - name: tmp
        emptyDir: {}
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: legacy-worker }
spec:
  replicas: 1
  selector:
    matchLabels: { app: legacy-worker }
  template:
    metadata:
      labels: { app: legacy-worker }
    spec:
      automountServiceAccountToken: false
      securityContext:
        runAsNonRoot: true
        runAsUser: 65534
        seccompProfile: { type: RuntimeDefault }
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo working; sleep 10; done"]
        securityContext:
          allowPrivilegeEscalation: false
          capabilities: { drop: ["ALL"] }
EOF
kubectl -n $N rollout status deploy/legacy-api --timeout=120s
kubectl -n $N rollout status deploy/legacy-worker --timeout=120s
# A5
kubectl label ns $N pod-security.kubernetes.io/enforce=restricted --dry-run=server
kubectl label ns $N pod-security.kubernetes.io/enforce=restricted --overwrite
kubectl -n $N rollout restart deploy/legacy-api deploy/legacy-worker
kubectl -n $N rollout status deploy/legacy-api --timeout=120s
kubectl -n $N rollout status deploy/legacy-worker --timeout=120s
