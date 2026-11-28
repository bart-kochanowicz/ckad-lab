#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-01
kubectl -n $N expose deployment api --name=api --port=80 --target-port=5678
kubectl -n $N expose deployment api --name=api-nodeport --type=NodePort --port=80 --target-port=5678
kubectl -n $N patch svc api-nodeport --type=json -p '[{"op":"replace","path":"/spec/ports/0/nodePort","value":30081}]'
echo api.$N.svc.cluster.local > "$CKAD_ANSWERS/5.01/dns.txt"
kubectl -n $N get svc,endpointslices
