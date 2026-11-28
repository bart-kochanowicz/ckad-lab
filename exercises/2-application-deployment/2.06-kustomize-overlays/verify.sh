#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-06
cm_used() {
  cm="$(jp $N deploy/prod-web '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}')"
  case "$cm" in prod-web-config-*) exists $N "configmap/$cm" ;; *) return 1 ;; esac
}
cm_value() {
  cm="$(jp $N deploy/prod-web '{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}')"
  jp_eq $N "configmap/$cm" '{.data.LOG_LEVEL}' warn
}
section "2.06 Kustomize"
check "overlay answers/2.06/overlays/prod/kustomization.yaml exists" test -s "$CKAD_ANSWERS/2.06/overlays/prod/kustomization.yaml"
check "Deployment prod-web: 3 ready replicas" deploy_ready $N prod-web 3
check "image nginx:1.28-alpine" jp_eq $N deploy/prod-web '{.spec.template.spec.containers[0].image}' nginx:1.28-alpine
check "label env=prod in the Pod template and the selector" jp_eq $N deploy/prod-web '{.spec.template.metadata.labels.env}/{.spec.selector.matchLabels.env}' 'prod/prod'
check "Service prod-web exists" exists $N svc/prod-web
check -p 2 "envFrom points to the generated ConfigMap prod-web-config-<hash>" cm_used
check "the ConfigMap contains LOG_LEVEL=warn" cm_value
summary
