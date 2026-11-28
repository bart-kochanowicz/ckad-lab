#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-05
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  replicas: 1
  selector:
    matchLabels: { tier: api }
  template:
    metadata:
      labels: { tier: api, app: api-v2 }
    spec:
      containers:
      - name: api
        image: hashicorp/http-echo:1.0
        args: ["-text=api-ok", "-listen=:5678"]
---
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  selector: { tier: api }
  ports:
  - port: 80
    targetPort: 5678
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: client
spec:
  replicas: 1
  selector:
    matchLabels: { component: client }
  template:
    metadata:
      labels: { component: client, role: frontend }
    spec:
      containers:
      - name: client
        image: busybox:1.36
        command: ["sleep", "infinity"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny-all
spec:
  podSelector: {}
  policyTypes: ["Ingress", "Egress"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-dns
spec:
  podSelector: {}
  policyTypes: ["Egress"]
  egress:
  - to:
    - namespaceSelector:
        matchLabels: { kubernetes.io/metadata.name: kube-system }
      podSelector:
        matchLabels: { k8s-app: kube-dns }
    ports:
    - { protocol: UDP, port: 53 }
    - { protocol: TCP, port: 53 }
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-ingress
spec:
  podSelector:
    matchLabels: { app: api }
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - podSelector:
        matchLabels: { role: client }
    ports:
    - { protocol: TCP, port: 5678 }
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: client-egress
spec:
  podSelector:
    matchLabels: { role: client }
  policyTypes: ["Egress"]
  egress:
  - to:
    - podSelector:
        matchLabels: { app: api }
    ports:
    - { protocol: TCP, port: 5678 }
EOF
wait_deploy $N api; wait_deploy $N client
kubectl -n $N get netpol -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.generation} {end}' > "$(answers_dir 5.05)/.netpol"
