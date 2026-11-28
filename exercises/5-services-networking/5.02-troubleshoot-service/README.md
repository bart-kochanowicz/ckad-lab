# 5.02 Troubleshooting a Service: selector and targetPort

**Domain:** Services and Networking • **Namespace:** `ex-5-02` • **Time:** ~8 min

## Context
Ticket: "`http://web.ex-5-02` does not respond." Deployment **`web`** (podinfo) works fine –
**you must not change it**. The problem is in the Service.

## Task
Fix Service **`web`** (port 80) so that it routes traffic to the Pods of Deployment `web`.

## Criteria (checked by `ckad check 5.02`)
- Service `web` has endpoints and responds on port 80; Deployment `web` was not modified.

<details>
<summary>💡 Hint</summary>

Diagnosis path: `k get svc web -o wide` (selector) → `k get pods --show-labels` →
`k get endpointslices -l kubernetes.io/service-name=web` → `k describe pod` (container port).
No endpoints = wrong selector; endpoints exist but the connection is refused = wrong targetPort.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/
