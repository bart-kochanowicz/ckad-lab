#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s04-secure
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata: { name: legacy-api }
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { name: legacy-api-edit }
roleRef: { apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: edit }
subjects:
- { kind: ServiceAccount, name: legacy-api, namespace: s04-secure }
---
apiVersion: v1
kind: ConfigMap
metadata: { name: api-settings }
data: { FEATURE_FLAGS: "checkout-v2" }
---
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
      containers:
      - name: api
        image: nginx:1.27-alpine
        env:
        - name: DB_PASSWORD
          value: hunter2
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
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo working; sleep 10; done"]
EOF
wait_deploy $N legacy-api; wait_deploy $N legacy-worker
