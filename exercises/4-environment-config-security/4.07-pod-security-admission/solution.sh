#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-07
kubectl label ns $N pod-security.kubernetes.io/enforce=restricted pod-security.kubernetes.io/warn=restricted --overwrite
kubectl -n $N run test --image=nginx:1.27-alpine > "$CKAD_ANSWERS/4.07/rejected.txt" 2>&1
cat "$CKAD_ANSWERS/4.07/rejected.txt"
kubectl -n $N patch deploy legacy --type=strategic -p '
spec:
  template:
    spec:
      securityContext:
        runAsNonRoot: true
        seccompProfile:
          type: RuntimeDefault
      containers:
      - name: nginx-unprivileged
        securityContext:
          allowPrivilegeEscalation: false
          capabilities:
            drop: ["ALL"]
'
kubectl -n $N rollout status deploy/legacy --timeout=120s
