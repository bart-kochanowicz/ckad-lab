# S06 – Batch pipeline: nightly reports

**Type:** workloads + storage • **Namespace:** `s06-batch` • **Time:** ~20 min • **Points:** 16

## Story
The finance department wants a report generated every night and wants to browse the report archive.

## Tasks
1. **(2 pts)** PVC `reports`: `200Mi`, `ReadWriteOnce`, StorageClass `standard`.
2. **(6 pts)** CronJob `nightly-report`, schedule `0 3 * * *`, no concurrent runs. In the Job:
   `backoffLimit: 2`, `activeDeadlineSeconds: 120`, `ttlSecondsAfterFinished: 3600`. Pod (`restartPolicy: Never`):
   - init container `fetch` (`busybox:1.36`) writes `raw data from source` to `/work/input.txt`,
   - container `process` (`busybox:1.36`) runs `wc -c < /work/input.txt > /reports/report-$(date +%s).txt`,
   - `/work` is an `emptyDir`, `/reports` is the PVC `reports`.
3. **(3 pts)** Without waiting until 3:00, manually run Job `manual-run` **from the CronJob's template** and make sure it completed.
4. **(5 pts)** Deployment `report-viewer` (`nginx:1.27-alpine`) mounts PVC `reports` **read-only** at
   `/usr/share/nginx/html`, and Service `report-viewer` (port 80) exposes it. The report must be visible in the viewer container.

<details>
<summary>💡 Hints</summary>

`k create job manual-run --from=cronjob/nightly-report`. An RWO PVC from `local-path` is tied to one node –
the scheduler places later Pods on the same node on its own (PV node affinity).
</details>
