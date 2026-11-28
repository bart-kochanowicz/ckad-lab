#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-02
section "2.02 Blue/green"
check "web-green: 2 ready replicas" deploy_ready $N web-green 2
check "web-green: Pod labels app=web,version=green" jp_eq $N deploy/web-green '{.spec.template.metadata.labels.app}/{.spec.template.metadata.labels.version}' 'web/green'
check "Service web selects version=green" jp_eq $N svc/web '{.spec.selector.version}' green
check -p 2 "Service web returns 'green'" http_ok ckad-tools "" "http://web.$N" '^green'
check "web-blue exists and has 0 replicas" jp_eq $N deploy/web-blue '{.spec.replicas}' 0
summary
