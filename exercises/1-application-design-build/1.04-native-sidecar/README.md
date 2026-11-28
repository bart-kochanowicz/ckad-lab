# 1.04 Sidecar pattern (native sidecar): log shipping

**Domain:** Application Design and Build • **Namespace:** `ex-1-04` • **Time:** ~8 min

## Context
Deployment **`app`** writes its logs to the file `/var/log/app/app.log` (volume `logs`, emptyDir)
instead of stdout – so `kubectl logs` shows nothing.

## Task
1. Add a **native sidecar** named **`log-shipper`** (`busybox:1.36`) to Deployment `app`;
   it prints the file to stdout with `tail -F /var/log/app/app.log`.
   - the sidecar must be defined so that it starts **before** the application and runs for the whole Pod lifecycle,
   - it mounts the `logs` volume at `/var/log/app` **read-only**.
2. Check the logs with `kubectl logs deploy/app -c log-shipper`.

## Criteria (checked by `ckad check 1.04`)
- `log-shipper` is an init container with `restartPolicy: Always` and mounts `logs` read-only.
- The Deployment is ready and the sidecar logs contain `order processed`.

<details>
<summary>💡 Hint</summary>

A native sidecar (stable since K8s 1.33) = an entry in `initContainers` with `restartPolicy: Always`.
A classic sidecar (a second entry in `containers`) also works, but gives no start-order guarantee and
blocks Job completion.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/
