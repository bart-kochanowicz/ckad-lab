#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-05
A="$CKAD_ANSWERS/2.05"
chart_is() { helm list -n $N -f '^frontend$' -o json | grep -q "\"chart\":\"$1\""; }
no_legacy() { ! helm status legacy -n $N >/dev/null 2>&1; }
rendered_ok() { file_has "$A/rendered.yaml" '^kind: Deployment' && file_has "$A/rendered.yaml" 'replicas: 5'; }
only_frontend() { [ "$(helm list -n $N -q | wc -l | tr -d ' ')" -eq 1 ]; }
section "2.05 Helm management"
check "chart-version.txt = 6.7.0" file_eq "$A/chart-version.txt" 6.7.0
check "frontend: chart podinfo-6.7.1" chart_is podinfo-6.7.1
check "frontend-podinfo: 2 ready replicas" deploy_ready $N frontend-podinfo 2
check "frontend-podinfo: memory limit 128Mi" jp_eq $N deploy/frontend-podinfo '{.spec.template.spec.containers[0].resources.limits.memory}' 128Mi
check "values.yaml exists and sets replicaCount: 2" file_has "$A/values.yaml" 'replicaCount: *2'
check "release legacy uninstalled" no_legacy
check "rendered.yaml: Deployment with replicas: 5" rendered_ok
check "rendered.yaml was not installed (no releases other than frontend)" only_frontend
summary
