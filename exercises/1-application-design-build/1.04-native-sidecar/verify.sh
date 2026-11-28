#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-04
P='{.spec.template.spec.initContainers[?(@.name=="log-shipper")]'
logs_ok() {
  for p in $(kubectl -n $N get pods -l app=app -o name); do
    kubectl -n $N logs "$p" -c log-shipper --tail=20 2>/dev/null | grep -q "order processed" && return 0
  done
  return 1
}
section "1.04 Native sidecar"
check "log-shipper is in initContainers" jp_eq $N deploy/app "$P.name}" log-shipper
check "log-shipper has restartPolicy: Always (native sidecar)" jp_eq $N deploy/app "$P.restartPolicy}" Always
check "log-shipper mounts logs at /var/log/app" jp_eq $N deploy/app "$P.volumeMounts[?(@.name==\"logs\")].mountPath}" /var/log/app
check "mount is read-only" jp_eq $N deploy/app "$P.volumeMounts[?(@.name==\"logs\")].readOnly}" true
check "Deployment app is ready" deploy_ready $N app
check -p 2 "sidecar logs contain 'order processed'" logs_ok
summary
