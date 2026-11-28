#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-03
ep5() {
  n="$(kubectl -n $N get endpointslices -l kubernetes.io/service-name=api -o jsonpath='{range .items[*].endpoints[?(@.conditions.ready==true)]}{.addresses[0]}{"\n"}{end}' | grep -c .)"
  [ "$n" -eq 5 ]
}
section "2.03 Canary"
check "api-canary: 1 ready replica" deploy_ready $N api-canary 1
check "api-canary: labels app=api,track=canary" jp_eq $N deploy/api-canary '{.spec.template.metadata.labels.app}/{.spec.template.metadata.labels.track}' 'api/canary'
check "api-stable: still 4 replicas" deploy_ready $N api-stable 4
check -p 2 "Service api has 5 ready endpoints (20% canary)" ep5
check "Service api-canary selects track=canary" jp_eq $N svc/api-canary '{.spec.selector.track}' canary
check "Service api-canary returns v2" http_ok ckad-tools "" "http://api-canary.$N" '^v2'
summary
