#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-02
ds_all_nodes() {
  nodes="$(kubectl get nodes --no-headers | wc -l | tr -d ' ')"
  jp_eq $N ds/log-agent '{.status.numberReady}' "$nodes" && jp_eq $N ds/log-agent '{.status.desiredNumberScheduled}' "$nodes"
}
api_ok() { deploy_ready $N api 3 && jp_eq $N deploy/api '{.spec.template.spec.containers[0].image}' nginx:1.27-alpine; }
section "1.02 Workload resources"
check "DaemonSet log-agent exists" exists $N daemonset/log-agent
check -p 2 "log-agent runs on all nodes (including the control plane)" ds_all_nodes
check "CronJob report: schedule */15 * * * *" jp_eq $N cronjob/report '{.spec.schedule}' '*/15 * * * *'
check "CronJob report: concurrencyPolicy Forbid" jp_eq $N cronjob/report '{.spec.concurrencyPolicy}' Forbid
check "CronJob report: history 2 successful / 1 failed" jp_eq $N cronjob/report '{.spec.successfulJobsHistoryLimit}/{.spec.failedJobsHistoryLimit}' '2/1'
check "Job migrate: completions=3 parallelism=2 backoffLimit=2" jp_eq $N job/migrate '{.spec.completions}/{.spec.parallelism}/{.spec.backoffLimit}' '3/2/2'
check "Job migrate finished 3 successful completions" jp_eq $N job/migrate '{.status.succeeded}' 3
check "Deployment api: 3 ready replicas, image nginx:1.27-alpine" api_ok
summary
