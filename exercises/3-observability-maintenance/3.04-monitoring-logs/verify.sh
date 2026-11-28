#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-3-04
A="$CKAD_ANSWERS/3.04"
top_ok() { file_eq "$A/top-pod.txt" "$(kubectl -n $N get pods -l app=cpu-burner -o jsonpath='{.items[0].metadata.name}')"; }
audit_ok() { grep -q AUDIT "$A/audit.log" && ! grep -q heartbeat "$A/audit.log"; }
section "3.04 Monitoring and logs"
check "top-pod.txt = the cpu-burner Pod" top_ok
check "worker-previous.log contains the error of the previous instance" file_has "$A/worker-previous.log" 'database connection refused'
check "audit.log contains the logs of the audit container (and only those)" audit_ok
check "nodes.txt contains node usage" file_has "$A/nodes.txt" 'ckad-worker.*[0-9]+m'
check "events.txt contains events from the namespace" file_has "$A/events.txt" '(BackOff|Started|Pulled|Created|Scheduled)'
summary
