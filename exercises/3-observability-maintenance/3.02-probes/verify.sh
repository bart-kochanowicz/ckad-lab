#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-02
C='{.spec.template.spec.containers[0]'
section "3.02 Probes"
check "startupProbe: GET /healthz:9898" jp_eq $N deploy/podinfo "$C.startupProbe.httpGet.path}:$C.startupProbe.httpGet.port}" '/healthz:9898'
check "startupProbe: periodSeconds=2 failureThreshold=30" jp_eq $N deploy/podinfo "$C.startupProbe.periodSeconds}/$C.startupProbe.failureThreshold}" '2/30'
check "livenessProbe: GET /healthz:9898" jp_eq $N deploy/podinfo "$C.livenessProbe.httpGet.path}:$C.livenessProbe.httpGet.port}" '/healthz:9898'
check "livenessProbe: periodSeconds=10 failureThreshold=3" jp_eq $N deploy/podinfo "$C.livenessProbe.periodSeconds}/$C.livenessProbe.failureThreshold}" '10/3'
check "readinessProbe: GET /readyz:9898" jp_eq $N deploy/podinfo "$C.readinessProbe.httpGet.path}:$C.readinessProbe.httpGet.port}" '/readyz:9898'
check "readinessProbe: initialDelaySeconds=3 periodSeconds=5" jp_eq $N deploy/podinfo "$C.readinessProbe.initialDelaySeconds}/$C.readinessProbe.periodSeconds}" '3/5'
check "Deployment podinfo: 2 ready replicas" deploy_ready $N podinfo 2
summary
