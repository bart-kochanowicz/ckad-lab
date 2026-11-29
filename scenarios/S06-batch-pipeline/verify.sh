#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s06-batch
J='{.spec.jobTemplate.spec'
P='{.spec.jobTemplate.spec.template.spec'
cj_job() { jp_eq $N cronjob/nightly-report "$J.backoffLimit}/$J.activeDeadlineSeconds}/$J.ttlSecondsAfterFinished}" '2/120/3600'; }
cj_pod() {
  jp_eq $N cronjob/nightly-report "$P.initContainers[0].name}/$P.containers[0].name}/$P.restartPolicy}" 'fetch/process/Never' &&
    jp_eq $N cronjob/nightly-report "$P.volumes[?(@.persistentVolumeClaim.claimName==\"reports\")].name}" "$(jp $N cronjob/nightly-report "$P.containers[0].volumeMounts[?(@.mountPath==\"/reports\")].name}")"
}
from_cron() { jp_eq $N job/manual-run '{.metadata.annotations.cronjob\.kubernetes\.io/instantiate}' manual; }
report_visible() { kubectl -n $N exec "$(live_pod $N app=report-viewer)" -- sh -c 'cat /usr/share/nginx/html/report-*.txt' 2>/dev/null | grep -qx 21; }
section "S06 Storage"
check -p 2 "PVC reports: Bound, 200Mi, RWO" jp_eq $N pvc/reports '{.status.phase}/{.spec.resources.requests.storage}/{.spec.accessModes[0]}' 'Bound/200Mi/ReadWriteOnce'
section "S06 CronJob"
check "schedule '0 3 * * *', concurrencyPolicy Forbid" jp_eq $N cronjob/nightly-report '{.spec.schedule}|{.spec.concurrencyPolicy}' '0 3 * * *|Forbid'
check -p 2 "Job: backoffLimit 2, activeDeadlineSeconds 120, ttl 3600" cj_job
check -p 3 "Pod: init fetch, container process, restartPolicy Never, PVC at /reports" cj_pod
section "S06 Manual run"
check "Job manual-run created from the CronJob" from_cron
check -p 2 "Job manual-run completed successfully" jp_eq $N job/manual-run '{.status.succeeded}' 1
section "S06 Viewer"
check "report-viewer is ready" deploy_ready $N report-viewer
check "PVC mounted read-only" jp_eq $N deploy/report-viewer '{.spec.template.spec.containers[0].volumeMounts[?(@.mountPath=="/usr/share/nginx/html")].readOnly}' true
check "Service report-viewer exists" exists $N svc/report-viewer
check -p 2 "the report (21 input bytes) is visible in the viewer" report_visible
summary
