#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-01
kubectl -n $N create configmap app-config --from-literal=APP_MODE=production --from-literal=APP_PORT=8080
kubectl -n $N create configmap nginx-conf --from-file="$CKAD_ANSWERS/4.01/default.conf"
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app
spec:
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    envFrom:
    - configMapRef:
        name: app-config
    env:
    - name: MODE
      valueFrom:
        configMapKeyRef:
          name: app-config
          key: APP_MODE
    volumeMounts:
    - name: conf
      mountPath: /etc/nginx/conf.d
  volumes:
  - name: conf
    configMap:
      name: nginx-conf
EOF
kubectl -n $N wait --for=condition=Ready pod/app --timeout=60s
