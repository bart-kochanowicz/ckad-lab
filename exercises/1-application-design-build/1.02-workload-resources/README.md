# 1.02 Choose the right workload: Deployment, DaemonSet, Job, CronJob

**Domain:** Application Design and Build • **Namespace:** `ex-1-02` • **Time:** ~10 min

## Context
Four teams sent you requirements. For each one, **pick the right resource type** and create it
in namespace `ex-1-02`. Use the image `busybox:1.36` unless stated otherwise.

## Task
1. **`log-agent`** – exactly one Pod on **every** cluster node (including the control plane),
   command: `sh -c 'while true; do echo collecting; sleep 30; done'`.
2. **`report`** – runs every 15 minutes, command `sh -c 'date; echo report'`.
   Keep 2 successful and 1 failed run. A new run must not start while the previous one is still running.
3. **`migrate`** – a one-off task: it must succeed **3 times**, at most **2 in parallel**, with at most
   **2 retries** on failure. Command: `sh -c 'echo migrated'`.
4. **`api`** – a stateless service, 3 replicas, image `nginx:1.27-alpine`.

## Criteria (checked by `ckad check 1.02`)
- `log-agent` runs on all 3 nodes.
- `report` has schedule `*/15 * * * *`, history limits 2/1 and concurrency policy `Forbid`.
- `migrate` finished 3 successful completions with `parallelism: 2`, `backoffLimit: 2`.
- `api` has 3 ready replicas.

<details>
<summary>💡 Hint</summary>

- `k create deploy|job|cronjob ... $do > file.yaml` – generate a skeleton, then edit it.
- There is no generator for DaemonSet: generate a Deployment, change `kind`, remove `replicas` and `strategy`.
- The control-plane node has the taint `node-role.kubernetes.io/control-plane:NoSchedule`.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/workloads/controllers/daemonset/
- https://kubernetes.io/docs/concepts/workloads/controllers/cron-jobs/
- https://kubernetes.io/docs/concepts/workloads/controllers/job/
