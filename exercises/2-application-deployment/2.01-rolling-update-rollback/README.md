# 2.01 Rolling update, revision history and rollback

**Domain:** Application Deployment • **Namespace:** `ex-2-01` • **Time:** ~8 min

## Context
Deployment **`web`** (4 replicas, `nginx:1.27-alpine`) is running in `ex-2-01`. An update must not
reduce the service's availability, not even for a moment.

## Task
1. Set the `RollingUpdate` strategy with `maxSurge: 1` and `maxUnavailable: 0`.
2. Update the image to `nginx:1.28-alpine` and set the annotation
   `kubernetes.io/change-cause: "upgrade to 1.28"`. Wait for the rollout to finish.
3. The team ships a broken image `nginx:9.99-broken`. Deploy it and observe that the old Pods keep serving traffic.
4. Roll the broken version back to the previous revision (1.28).
5. Save the output of `kubectl rollout history` for `web` to `answers/2.01/history.txt`.

## Criteria (checked by `ckad check 2.01`)
- Strategy `maxSurge=1`, `maxUnavailable=0`; image `nginx:1.28-alpine`; 4 ready replicas.
- At least 3 ReplicaSets exist (3 different revisions); `history.txt` contains `upgrade to 1.28`.

<details>
<summary>💡 Hint</summary>

`k set image deploy/web nginx=...`, `k annotate deploy/web kubernetes.io/change-cause=... --overwrite`,
`k rollout status|history|undo deploy/web [--to-revision=N]`. Get the container name with
`k get deploy web -o jsonpath='{.spec.template.spec.containers[*].name}'`.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#rolling-back-a-deployment
