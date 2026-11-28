#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-02
kubectl -n $N patch deploy podinfo --type=strategic -p '
spec:
  template:
    spec:
      containers:
      - name: podinfo
        startupProbe:
          httpGet: { path: /healthz, port: 9898 }
          periodSeconds: 2
          failureThreshold: 30
        livenessProbe:
          httpGet: { path: /healthz, port: 9898 }
          periodSeconds: 10
          failureThreshold: 3
        readinessProbe:
          httpGet: { path: /readyz, port: 9898 }
          initialDelaySeconds: 3
          periodSeconds: 5
'
kubectl -n $N rollout status deploy/podinfo --timeout=120s
