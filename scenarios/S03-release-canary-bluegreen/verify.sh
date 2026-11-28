#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s03-release
v2_rs() { [ "$(kubectl -n $N get rs -l app=store,version=v2 --no-headers | wc -l | tr -d ' ')" -ge 2 ]; }
rolled_back() { jp_eq $N deploy/store-v2 '{.spec.template.spec.containers[0].args[0]}' '-text=store v2' && v2_rs; }
only_v2() {
  for _ in 1 2 3 4 5 6 7 8; do
    out="$(curl -fsS -m 3 -H 'Host: store.ckad.local' http://localhost:8080/ 2>/dev/null)"
    [ "$out" = "store v2" ] || return 1
  done
}
hist_ok() { kubectl -n $N rollout history deploy/store-v2 | grep -q 'hotfix v2.1'; }
section "S03 Canary"
check -p 2 "store-v2 exists with labels app=store,version=v2" jp_eq $N deploy/store-v2 '{.spec.template.metadata.labels.app}/{.spec.template.metadata.labels.version}' 'store/v2'
check "canary-share.txt = 25" file_eq "$CKAD_ANSWERS/S03/canary-share.txt" 25
section "S03 Blue/green"
check -p 2 "Service store selects version=v2" jp_eq $N svc/store '{.spec.selector.version}' v2
check -p 2 "store-v2: 3 ready replicas" deploy_ready $N store-v2 3
check "store-v1 exists and has 0 replicas" jp_eq $N deploy/store-v1 '{.spec.replicas}' 0
section "S03 Hotfix + rollback"
check -p 2 "store-v2 strategy: maxSurge=1, maxUnavailable=0" jp_eq $N deploy/store-v2 '{.spec.strategy.rollingUpdate.maxSurge}/{.spec.strategy.rollingUpdate.maxUnavailable}' '1/0'
check -p 2 "history contains the 'hotfix v2.1' revision" hist_ok
check -p 2 "after rollback: store-v2 serves 'store v2' and has ≥2 ReplicaSets" rolled_back
check -p 1 "Ingress store.ckad.local returns only 'store v2'" only_v2
summary
