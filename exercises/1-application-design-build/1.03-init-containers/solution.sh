#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-03
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  volumes:
  - name: content
    emptyDir: {}
  initContainers:
  - name: wait-for-db
    image: busybox:1.36
    command: ["sh", "-c", "until nslookup db.ex-1-03.svc.cluster.local; do echo waiting for db; sleep 2; done"]
  - name: init-content
    image: busybox:1.36
    command: ["sh", "-c", "echo '<h1>Prepared by init</h1>' > /work/index.html"]
    volumeMounts:
    - { name: content, mountPath: /work }
  containers:
  - name: nginx
    image: nginx:1.27-alpine
    volumeMounts:
    - { name: content, mountPath: /usr/share/nginx/html }
EOF
sleep 5
kubectl -n $N get pod web            # STATUS: Init:0/2
kubectl -n $N create service clusterip db --tcp=5432:5432
kubectl -n $N wait --for=condition=Ready pod/web --timeout=120s
