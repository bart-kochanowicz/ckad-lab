# 5.05 NetworkPolicy troubleshooting: fix the labels, not the policies

**Domain:** Services and Networking • **Namespace:** `ex-5-05` • **Time:** ~10 min

## Context
Network policies are in force in `ex-5-05` (default deny for incoming **and** outgoing traffic,
except DNS). Deployment **`client`** cannot connect to Service **`api`** (`http://api`).

## Task
Make the Pods of Deployment `client` able to fetch `http://api` (response `api-ok`).
**Do not modify or delete any NetworkPolicy** and do not change the selector of Service `api` – only change the labels
in the Pod templates of Deployments `client` and `api`.

## Criteria (checked by `ckad check 5.05`)
- `wget -qO- http://api` works from a `client` Pod; the policies are unchanged; an unlabeled Pod still has no access.

<details>
<summary>💡 Hint</summary>

Read every policy: `k describe netpol`. The traffic must be allowed **twice**: egress on the client side
and ingress on the server side. Test: `k exec deploy/client -- wget -qO- -T 3 http://api`.
A Deployment's `selector.matchLabels` is immutable – only change the additional template labels.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/services-networking/network-policies/
