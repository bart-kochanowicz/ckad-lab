#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-02
kubectl -n $N get svc web -o wide
kubectl -n $N get pods --show-labels
kubectl -n $N patch svc web --type=json -p '[
  {"op":"replace","path":"/spec/selector","value":{"app":"web-frontend"}},
  {"op":"replace","path":"/spec/ports/0/targetPort","value":9898}
]'
kubectl -n $N get endpointslices -l kubernetes.io/service-name=web
