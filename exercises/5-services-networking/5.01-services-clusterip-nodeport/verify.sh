#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-01
ep2() { [ "$(kubectl -n $N get endpointslices -l kubernetes.io/service-name=api -o jsonpath='{.items[*].endpoints[*].addresses[0]}' | wc -w | tr -d ' ')" -eq 2 ]; }
nodeport_ok() {
  ip="$(jp - node/ckad-worker '{.status.addresses[?(@.type=="InternalIP")].address}')"
  http_ok ckad-tools "" "http://$ip:30081/" api-ok
}
section "5.01 Services"
check "api: type ClusterIP, port 80 → targetPort 5678" jp_eq $N svc/api '{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].targetPort}' 'ClusterIP/80/5678'
check "api: 2 endpoints" ep2
check "api responds from another namespace (api.ex-5-01)" http_ok ckad-tools "" "http://api.$N" api-ok
check "api-nodeport: NodePort, port 80, nodePort 30081" jp_eq $N svc/api-nodeport '{.spec.type}/{.spec.ports[0].port}/{.spec.ports[0].nodePort}' 'NodePort/80/30081'
check "api-nodeport responds on <node IP>:30081" nodeport_ok
check "dns.txt = api.ex-5-01.svc.cluster.local" file_eq "$CKAD_ANSWERS/5.01/dns.txt" api.ex-5-01.svc.cluster.local
summary
