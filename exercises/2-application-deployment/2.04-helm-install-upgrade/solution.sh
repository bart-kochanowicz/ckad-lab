#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-04
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update podinfo
helm search repo podinfo/podinfo --versions | head -5
helm install web podinfo/podinfo --version 6.7.1 -n $N --set replicaCount=2 --set ui.message="Hello CKAD" --wait
helm upgrade web podinfo/podinfo --version 6.7.1 -n $N --reuse-values --set replicaCount=3 --wait
helm history web -n $N
helm rollback web 1 -n $N --wait
helm get values web -n $N > "$CKAD_ANSWERS/2.04/values.yaml"
helm list -n $N
