#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-02
unchanged() { [ "$(jp $N deploy/web '{.metadata.generation}')" = "$(cat "$CKAD_ANSWERS/5.02/.generation" 2>/dev/null)" ]; }
eps() { kubectl -n $N get endpointslices -l kubernetes.io/service-name=web -o jsonpath='{.items[*].endpoints[*].addresses[0]}' | grep -q .; }
section "5.02 Troubleshooting a Service"
check "Service web has endpoints" eps
check "Service web points to container port 9898" jp_eq $N svc/web '{.spec.ports[0].targetPort}' 9898
check -p 2 "http://web.ex-5-02 responds (podinfo)" http_ok ckad-tools "" "http://web.$N" hostname
check "Deployment web is unchanged" unchanged
summary
