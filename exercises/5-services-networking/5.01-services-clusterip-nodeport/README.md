# 5.01 Service: ClusterIP, NodePort, port vs targetPort, DNS

**Domain:** Services and Networking • **Namespace:** `ex-5-01` • **Time:** ~8 min

## Context
Deployment **`api`** (2 replicas, label `app=api`) listens on container port **5678**.

## Task
1. Expose `api` through a ClusterIP Service **`api`** on port **80**.
2. Expose `api` through a NodePort Service **`api-nodeport`**: port 80, nodePort **30081**.
3. Save the fully qualified DNS name (FQDN) of Service `api` to `answers/5.01/dns.txt`.

## Criteria (checked by `ckad check 5.01`)
- `api`: ClusterIP 80→5678, 2 endpoints, responds `api-ok` from another namespace.
- `api-nodeport`: NodePort 30081 responds on a node IP.
- `dns.txt` contains the correct FQDN.

<details>
<summary>💡 Hint</summary>

`k expose deploy api --name=api --port=80 --target-port=5678`. Set the nodePort with `k edit svc`
or in YAML (`$do`). FQDN: `<service>.<namespace>.svc.cluster.local`.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/services-networking/service/
- https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/
