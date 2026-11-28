#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-04
kubectl -n $N patch deployment app --type=strategic -p '
spec:
  template:
    spec:
      initContainers:
      - name: log-shipper
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -F /var/log/app/app.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
          readOnly: true
'
kubectl -n $N rollout status deploy/app --timeout=120s
sleep 5
kubectl -n $N logs -l app=app -c log-shipper --tail=3
