#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-1-04
kubectl -n ex-1-04 apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app
spec:
  replicas: 1
  selector:
    matchLabels: { app: app }
  template:
    metadata:
      labels: { app: app }
    spec:
      volumes:
      - name: logs
        emptyDir: {}
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo \"$(date) order processed\" >> /var/log/app/app.log; sleep 2; done"]
        volumeMounts:
        - { name: logs, mountPath: /var/log/app }
EOF
wait_deploy ex-1-04 app
