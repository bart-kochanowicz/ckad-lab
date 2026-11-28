# 2.03 Canary deployment with a traffic split by replica count

**Domain:** Application Deployment • **Namespace:** `ex-2-03` • **Time:** ~8 min

## Context
Deployment **`api-stable`** (4 replicas, labels `app=api, track=stable`, responds `v1`)
backs Service **`api`**, which selects Pods only by `app=api`.

## Task
1. Create Deployment **`api-canary`** (image `hashicorp/http-echo:1.0`, arguments `-text=v2` and
   `-listen=:5678`, Pod labels `app=api, track=canary`) so that it receives **about 20%** of the
   traffic of Service `api` (5 Pods in total behind the Service – do not change the replica count of `api-stable`).
2. Create Service **`api-canary`** (port 80 → 5678) that routes traffic **only** to the canary
   (for QA testing).

## Criteria (checked by `ckad check 2.03`)
- `api-canary` has 1 ready replica, `api-stable` has 4.
- Service `api` has 5 endpoints; Service `api-canary` returns `v2`.

<details>
<summary>💡 Hint</summary>

Canary share ≈ canary_replicas / (stable_replicas + canary_replicas). Precise traffic splitting needs
Ingress/Gateway API or a service mesh – for CKAD, splitting by replicas is enough.
Endpoints: `k get endpointslices -l kubernetes.io/service-name=api`.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/workloads/management/#canary-deployments
