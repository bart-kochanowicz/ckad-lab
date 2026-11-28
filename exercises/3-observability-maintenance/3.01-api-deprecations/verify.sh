#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-01
A="$CKAD_ANSWERS/3.01"
no_beta() { ! grep -Eq 'apiVersion: *[a-z./]*v[0-9]+beta' "$A"/manifests/*.yaml; }
section "3.01 Deprecations"
check "manifests do not use beta versions" no_beta
check "Deployment legacy-app: 2 ready replicas" deploy_ready $N legacy-app 2
check "CronJob cleanup exists (batch/v1)" exists $N cronjob.v1.batch/cleanup
check "HPA legacy-app exists (autoscaling/v2)" exists $N horizontalpodautoscaler.v2.autoscaling/legacy-app
check "PDB legacy-app exists (policy/v1)" exists $N poddisruptionbudget.v1.policy/legacy-app
check "Ingress legacy → legacy-app:80" jp_eq $N ingress/legacy '{.spec.rules[0].http.paths[0].backend.service.name}:{.spec.rules[0].http.paths[0].backend.service.port.number}' 'legacy-app:80'
check "Service legacy-app exists" exists $N svc/legacy-app
check "ingress-api.txt = networking.k8s.io/v1" file_eq "$A/ingress-api.txt" networking.k8s.io/v1
summary
