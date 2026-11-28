#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-02
# 1. One Pod on every node => DaemonSet (+ toleration for the control-plane taint)
kubectl -n $N apply -f - <<'EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: log-agent
spec:
  selector:
    matchLabels: { app: log-agent }
  template:
    metadata:
      labels: { app: log-agent }
    spec:
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo collecting; sleep 30; done"]
EOF

# 2. Recurring => CronJob   (skeleton: k create cronjob report --image=busybox:1.36 --schedule='*/15 * * * *' $do -- sh -c '...')
# 3. One-off, N times => Job (skeleton: k create job migrate --image=busybox:1.36 $do -- sh -c 'echo migrated')
kubectl -n $N apply -f - <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report
spec:
  schedule: "*/15 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: report
            image: busybox:1.36
            command: ["sh", "-c", "date; echo report"]
---
apiVersion: batch/v1
kind: Job
metadata:
  name: migrate
spec:
  completions: 3
  parallelism: 2
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: migrate
        image: busybox:1.36
        command: ["sh", "-c", "echo migrated"]
EOF

# 4. Stateless service => Deployment
kubectl -n $N create deployment api --image=nginx:1.27-alpine --replicas=3

kubectl -n $N wait --for=condition=complete job/migrate --timeout=120s
kubectl -n $N rollout status ds/log-agent --timeout=120s
kubectl -n $N rollout status deploy/api --timeout=120s
