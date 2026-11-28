#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-5-05
client_ok() {
  p="$(live_pod $N component=client)"
  [ -n "$p" ] && kubectl -n $N exec "$p" -- wget -qO- -T 3 http://api 2>/dev/null | grep -q api-ok
}
np_unchanged() { [ "$(kubectl -n $N get netpol -o jsonpath='{range .items[*]}{.metadata.name}={.metadata.generation} {end}')" = "$(cat "$CKAD_ANSWERS/5.05/.netpol" 2>/dev/null)" ]; }
section "5.05 NetworkPolicy troubleshooting"
check -p 3 "client → http://api works" client_ok
check "NetworkPolicies unchanged" np_unchanged
check "Service api: selector tier=api (unchanged)" jp_eq $N svc/api '{.spec.selector}' '{"tier":"api"}'
check "an unlabeled Pod still cannot reach api" http_blocked $N "" "http://api"
summary
