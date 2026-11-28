#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-04
ns_fresh $N
kubectl -n $N apply -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cpu-burner
spec:
  replicas: 1
  selector:
    matchLabels: { app: cpu-burner }
  template:
    metadata:
      labels: { app: cpu-burner }
    spec:
      containers:
      - name: burner
        image: busybox:1.36
        command: ["sh", "-c", "while true; do :; done"]
        resources:
          limits: { cpu: 300m, memory: 32Mi }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: idle
spec:
  replicas: 2
  selector:
    matchLabels: { app: idle }
  template:
    metadata:
      labels: { app: idle }
    spec:
      containers:
      - name: idle
        image: busybox:1.36
        command: ["sleep", "infinity"]
---
apiVersion: v1
kind: Pod
metadata:
  name: worker
spec:
  containers:
  - name: worker
    image: busybox:1.36
    # the first instance fails, later ones keep running (the marker in the emptyDir survives a container restart)
    command: ["sh", "-c", "if [ -f /state/crashed ]; then echo 'worker recovered'; sleep infinity; fi; touch /state/crashed; echo starting worker; sleep 3; echo 'ERROR: database connection refused (db:5432)'; exit 1"]
    volumeMounts:
    - { name: state, mountPath: /state }
  volumes:
  - name: state
    emptyDir: {}
---
apiVersion: v1
kind: Pod
metadata:
  name: multi
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh", "-c", "while true; do echo app heartbeat; sleep 5; done"]
  - name: audit
    image: busybox:1.36
    command: ["sh", "-c", "while true; do echo 'AUDIT user=admin action=delete resource=orders'; sleep 5; done"]
EOF
