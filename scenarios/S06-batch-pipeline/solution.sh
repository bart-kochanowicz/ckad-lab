#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s06-batch
kubectl -n $N apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: reports
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: standard
  resources:
    requests:
      storage: 200Mi
---
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-report
spec:
  schedule: "0 3 * * *"
  concurrencyPolicy: Forbid
  jobTemplate:
    spec:
      backoffLimit: 2
      activeDeadlineSeconds: 120
      ttlSecondsAfterFinished: 3600
      template:
        spec:
          restartPolicy: Never
          volumes:
          - name: work
            emptyDir: {}
          - name: reports
            persistentVolumeClaim:
              claimName: reports
          initContainers:
          - name: fetch
            image: busybox:1.36
            command: ["sh", "-c", "echo 'raw data from source' > /work/input.txt"]
            volumeMounts:
            - { name: work, mountPath: /work }
          containers:
          - name: process
            image: busybox:1.36
            command: ["sh", "-c", "wc -c < /work/input.txt > /reports/report-$(date +%s).txt"]
            volumeMounts:
            - { name: work, mountPath: /work }
            - { name: reports, mountPath: /reports }
EOF
kubectl -n $N create job manual-run --from=cronjob/nightly-report
kubectl -n $N wait --for=condition=complete job/manual-run --timeout=120s
kubectl -n $N apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-viewer
spec:
  replicas: 1
  selector:
    matchLabels: { app: report-viewer }
  template:
    metadata:
      labels: { app: report-viewer }
    spec:
      volumes:
      - name: reports
        persistentVolumeClaim:
          claimName: reports
      containers:
      - name: nginx
        image: nginx:1.27-alpine
        volumeMounts:
        - { name: reports, mountPath: /usr/share/nginx/html, readOnly: true }
EOF
kubectl -n $N expose deploy report-viewer --port=80
kubectl -n $N rollout status deploy/report-viewer --timeout=120s
