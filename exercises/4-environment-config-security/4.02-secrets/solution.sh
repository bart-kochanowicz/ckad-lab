#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-02
kubectl -n $N create secret generic db-credentials --from-literal=username=admin --from-literal=password=S3cr3tPass
kubectl -n $N create secret docker-registry regcred --docker-server=registry.example.com --docker-username=ckad --docker-password=pass123
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: db-client
spec:
  imagePullSecrets:
  - name: regcred
  containers:
  - name: client
    image: busybox:1.36
    command: ["sleep", "3600"]
    env:
    - name: DB_USER
      valueFrom:
        secretKeyRef:
          name: db-credentials
          key: username
    volumeMounts:
    - name: creds
      mountPath: /etc/db-creds
      readOnly: true
  volumes:
  - name: creds
    secret:
      secretName: db-credentials
      defaultMode: 0400
EOF
kubectl -n $N get secret legacy-token -o jsonpath='{.data.token}' | base64 -d > "$CKAD_ANSWERS/4.02/token.txt"
kubectl -n $N wait --for=condition=Ready pod/db-client --timeout=60s
