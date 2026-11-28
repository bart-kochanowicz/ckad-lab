#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s02-shop
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: pods-quota
spec:
  hard:
    pods: "4"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
spec:
  replicas: 2
  selector:
    matchLabels: { app: catalog }
  template:
    metadata:
      labels: { app: catalog }
    spec:
      containers:
      - name: catalog
        image: ghcr.io/stefanprodan/podinfo:6.7.1
        ports:
        - containerPort: 9898
        readinessProbe:
          httpGet: { path: /readyz, port: 9999 }
          periodSeconds: 3
---
apiVersion: v1
kind: Service
metadata:
  name: catalog
spec:
  selector: { app: catalogue }
  ports:
  - port: 80
    targetPort: 9898
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
spec:
  ingressClassName: traefik
  rules:
  - host: shop.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: catalog
            port: { number: 8080 }
---
apiVersion: v1
kind: Secret
metadata:
  name: cart-secrets
stringData:
  redis-password: s3cr3t
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cart
spec:
  replicas: 1
  selector:
    matchLabels: { app: cart }
  template:
    metadata:
      labels: { app: cart }
    spec:
      containers:
      - name: cart
        image: busybox:1.36
        command: ["sh", "-c", "echo connecting to redis; sleep infinity"]
        env:
        - name: REDIS_PASSWORD
          valueFrom:
            secretKeyRef:
              name: cart-secrets
              key: REDIS_PASSWORD
EOF
sleep 3
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
spec:
  replicas: 3
  selector:
    matchLabels: { app: checkout }
  template:
    metadata:
      labels: { app: checkout }
    spec:
      containers:
      - name: checkout
        image: busybox:1.36
        command: ["sleep", "infinity"]
EOF
