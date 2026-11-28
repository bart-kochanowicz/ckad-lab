#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-08
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata: { name: alpha }
---
apiVersion: v1
kind: ServiceAccount
metadata: { name: beta }
---
apiVersion: v1
kind: ServiceAccount
metadata: { name: gamma }
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: { name: config-reader }
rules:
- apiGroups: [""]
  resources: ["configmaps"]
  verbs: ["get", "list"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: { name: ops }
rules:
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get", "list", "create", "delete"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { name: alpha-config }
roleRef: { apiGroup: rbac.authorization.k8s.io, kind: Role, name: config-reader }
subjects:
- { kind: ServiceAccount, name: alpha, namespace: ex-4-08 }
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { name: team-ops }
roleRef: { apiGroup: rbac.authorization.k8s.io, kind: Role, name: ops }
subjects:
- { kind: ServiceAccount, name: gamma, namespace: ex-4-08 }
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: { name: auditors }
roleRef: { apiGroup: rbac.authorization.k8s.io, kind: ClusterRole, name: view }
subjects:
- { kind: ServiceAccount, name: beta, namespace: ex-4-08 }
---
apiVersion: apps/v1
kind: Deployment
metadata: { name: reporter }
spec:
  replicas: 1
  selector:
    matchLabels: { app: reporter }
  template:
    metadata:
      labels: { app: reporter }
    spec:
      serviceAccountName: alpha
      containers:
      - name: reporter
        image: busybox:1.36
        command: ["sleep", "infinity"]
EOF
