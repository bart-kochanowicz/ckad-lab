#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-06
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: db
spec:
  clusterIP: None
  selector: { app: db }
  ports:
  - port: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: db
spec:
  serviceName: db
  replicas: 2
  selector:
    matchLabels: { app: db }
  template:
    metadata:
      labels: { app: db }
    spec:
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        volumeMounts:
        - { name: data, mountPath: /usr/share/nginx/html }
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: ["ReadWriteOnce"]
      storageClassName: standard
      resources:
        requests:
          storage: 100Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: cache
spec:
  volumes:
  - name: scratch
    emptyDir:
      medium: Memory
      sizeLimit: 64Mi
  containers:
  - name: cache
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - { name: scratch, mountPath: /cache }
EOF
kubectl -n $N rollout status sts/db --timeout=180s
kubectl -n $N wait --for=condition=Ready pod/cache --timeout=60s
