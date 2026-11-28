# 4.03 Requests, limits, LimitRange and ResourceQuota

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-03` • **Time:** ~10 min

## Context
Namespace `ex-4-03` has the ResourceQuota `compute-quota`. First try to create a Pod without resources
(`k -n ex-4-03 run test --image=nginx:1.27-alpine`) and read the error message.

## Task
1. Create LimitRange **`defaults`** for containers: default limit `cpu: 200m, memory: 256Mi`,
   default request `cpu: 100m, memory: 128Mi`.
2. Create Pod **`heavy`** (`nginx:1.27-alpine`): requests `cpu: 500m, memory: 512Mi`, limits `cpu: 1, memory: 1Gi`.
3. Create Deployment **`light`** (2 replicas, `nginx:1.27-alpine`) **without** a `resources` section.
4. Save to `answers/4.03/quota-used.txt` the current `requests.cpu` usage of the quota (e.g. `250m`).
5. Save to `answers/4.03/qos.txt` the QoS class of Pod `heavy`.

## Criteria (checked by `ckad check 4.03`)
- The LimitRange has the required values; Pod `heavy` runs with the given resources.
- The `light` Pods received the default requests from the LimitRange and are running; the files contain the correct values.

<details>
<summary>💡 Hint</summary>

`k describe quota`, `k describe limitrange`, `k run heavy --image=... $do` + edit `resources`,
`k get pod heavy -o jsonpath='{.status.qosClass}'`. QoS: Guaranteed (requests = limits for everything),
Burstable (something is set, but not equal), BestEffort (nothing is set).
</details>

## Documentation
- https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
- https://kubernetes.io/docs/concepts/policy/limit-range/
- https://kubernetes.io/docs/concepts/policy/resource-quotas/
