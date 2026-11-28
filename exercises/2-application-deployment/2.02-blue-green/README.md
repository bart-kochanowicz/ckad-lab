# 2.02 Blue/green deployment by switching the Service selector

**Domain:** Application Deployment • **Namespace:** `ex-2-02` • **Time:** ~8 min

## Context
Deployment **`web-blue`** (labels `app=web, version=blue`) serves traffic through Service **`web`**.
The new version must be deployed side by side and switched over in one move, with an instant way back.

## Task
1. Create Deployment **`web-green`**: 2 replicas, image `hashicorp/http-echo:1.0`,
   arguments `-text=green` and `-listen=:8080`, Pod labels `app=web`, `version=green`.
2. Once `web-green` is ready, switch Service `web` to the green version.
3. Scale `web-blue` to 0 replicas (**do not delete it** – it is your fast rollback).

## Criteria (checked by `ckad check 2.02`)
- `web-green` has 2 ready replicas with labels `app=web,version=green`.
- Service `web` selects `version=green` and returns `green`.
- `web-blue` exists and has 0 replicas.

<details>
<summary>💡 Hint</summary>

Fastest way: `k get deploy web-blue -o yaml > green.yaml`, replace `blue`→`green`, remove `status`,
`resourceVersion`, `uid`. Switch: `k patch svc web -p '{"spec":{"selector":{"version":"green"}}}'`.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/services-networking/service/
- https://kubernetes.io/docs/concepts/workloads/management/
