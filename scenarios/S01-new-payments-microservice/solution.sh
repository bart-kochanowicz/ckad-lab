#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s01-payments
kubectl -n $N create configmap payments-config --from-literal=CURRENCY=PLN --from-literal=LEDGER_URL=http://ledger
kubectl -n $N create secret generic payments-secret --from-literal=API_KEY=pk_test_123
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: payments
automountServiceAccountToken: false
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments
spec:
  replicas: 3
  selector:
    matchLabels: { app: payments }
  template:
    metadata:
      labels: { app: payments }
    spec:
      serviceAccountName: payments
      securityContext:
        runAsNonRoot: true
        runAsUser: 65532
        seccompProfile: { type: RuntimeDefault }
      containers:
      - name: payments
        image: hashicorp/http-echo:1.0
        args: ["-text=payments-ok", "-listen=:8080"]
        ports:
        - containerPort: 8080
        envFrom:
        - configMapRef: { name: payments-config }
        - secretRef: { name: payments-secret }
        resources:
          requests: { cpu: 50m, memory: 32Mi }
          limits: { cpu: 200m, memory: 64Mi }
        readinessProbe:
          tcpSocket: { port: 8080 }
        livenessProbe:
          httpGet: { path: /, port: 8080 }
        securityContext:
          allowPrivilegeEscalation: false
          readOnlyRootFilesystem: true
          capabilities: { drop: ["ALL"] }
---
apiVersion: v1
kind: Service
metadata:
  name: payments
spec:
  selector: { app: payments }
  ports:
  - port: 80
    targetPort: 8080
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: payments
spec:
  ingressClassName: traefik
  rules:
  - host: payments.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: payments
            port: { number: 80 }
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: payments-ingress
spec:
  podSelector:
    matchLabels: { app: payments }
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels: { kubernetes.io/metadata.name: traefik }
    - podSelector:
        matchLabels: { app: checkout }
EOF
kubectl -n $N rollout status deploy/payments --timeout=120s
