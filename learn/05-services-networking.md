# 05 – Services and Networking (20%)

Scope: NetworkPolicy, Services (access and troubleshooting), Ingress.

## 1. Service

A Service gives a stable address (ClusterIP + DNS) to a changing set of Pods chosen by a **label selector**.
Endpoints (EndpointSlices) are the current IPs of the ready Pods.

| Type | Access |
|---|---|
| `ClusterIP` (default) | inside the cluster |
| `NodePort` | `<IP of any node>:<30000–32767>` |
| `LoadBalancer` | an external LB (in the cloud) |
| `ExternalName` | a DNS alias (CNAME) |
| headless (`clusterIP: None`) | DNS returns the Pod IPs (StatefulSet) |

**Ports:** `port` – the Service port; `targetPort` – the container port (a number or the **name** of a Pod port);
`nodePort` – the port on the nodes. **DNS:** `<svc>.<ns>.svc.cluster.local` (within the same namespace, `<svc>` is enough).

```bash
k expose deploy web --port=80 --target-port=8080 [--type=NodePort] [--name=web-svc]
k create service clusterip db --tcp=5432:5432
k create service nodeport web --tcp=80:8080 --node-port=30080
k get svc,endpointslices -o wide
```

### Troubleshooting a Service – in this order

1. `k get endpointslices -l kubernetes.io/service-name=web` – **empty?** → the selector does not match the Pod labels
   (`k get pods --show-labels`) or the Pods are not Ready (readinessProbe).
2. Endpoints exist, but there is no response → wrong `targetPort` (compare with `containerPort` / the port the app listens on).
3. Works from the same namespace but not from another → **NetworkPolicy**, or a short DNS name instead of the FQDN.
4. Test from inside the cluster: `k run tmp --rm -it --image=busybox:1.36 --restart=Never -- wget -qO- -T 2 http://web.ns`.

## 2. Ingress

HTTP(S) host/path rules → Service. Requires a running **controller** (usually ready-made in the exam;
in this lab: Traefik, class `traefik`).

```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: shop
spec:
  ingressClassName: traefik
  tls:                                   # optional
  - hosts: [shop.example.com]
    secretName: shop-tls                 # a Secret of type kubernetes.io/tls
  rules:
  - host: shop.example.com
    http:
      paths:
      - path: /api
        pathType: Prefix                 # Prefix | Exact | ImplementationSpecific
        backend:
          service:
            name: api
            port: { number: 8080 }       # the SERVICE port (not the container port)
      - path: /
        pathType: Prefix
        backend:
          service: { name: web, port: { number: 80 } }
```

```bash
k create ingress shop --class=traefik \
  --rule="shop.example.com/api*=api:8080" \        # trailing "*" = Prefix, no "*" = Exact
  --rule="shop.example.com/*=web:80" \
  [--rule="secure.example.com/*=web:80,tls=shop-tls"]
k get ingressclass
k describe ingress shop                            # backend "<error: ... not found>" = missing Service
curl -H "Host: shop.example.com" http://<controller-IP>/api
```

ingress-nginx was retired by the Kubernetes community (end of maintenance: March 2026); its successor is Gateway API
(out of scope for CKAD), but the **Ingress resource** itself remains stable and is on the exam.

## 3. NetworkPolicy

By default every Pod can talk to every other Pod. NetworkPolicy works **if the CNI supports it** (Calico, Cilium,
kindnet since kind 0.24). Policies are **additive** (they add up; there are no "deny" rules other than the default cut-off).

- A Pod selected by any policy with type `Ingress` → accepts **only** the traffic allowed by one of them.
- Likewise for `Egress`. Remember **DNS** (UDP/TCP 53 to kube-dns) when you restrict egress.
- Traffic must be allowed on **both** sides: the client's egress and the server's ingress.
- The ports in a policy are **Pod** ports (after Service translation), not Service ports.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-allow
spec:
  podSelector:
    matchLabels: { app: api }            # WHO it applies to ({} = every Pod in the namespace)
  policyTypes: ["Ingress", "Egress"]
  ingress:
  - from:
    - podSelector:                       # same namespace
        matchLabels: { role: frontend }
    - namespaceSelector:                 # OR: any Pod in namespaces with the label
        matchLabels: { team: monitoring }
    - namespaceSelector:                 # AND: role=probe Pods IN team=qa namespaces (one list element!)
        matchLabels: { team: qa }
      podSelector:
        matchLabels: { role: probe }
    - ipBlock: { cidr: 10.0.0.0/8, except: ["10.0.5.0/24"] }
    ports:
    - { protocol: TCP, port: 8080 }
  egress:
  - to:
    - namespaceSelector:
        matchLabels: { kubernetes.io/metadata.name: kube-system }
      podSelector:
        matchLabels: { k8s-app: kube-dns }
    ports:
    - { protocol: UDP, port: 53 }
    - { protocol: TCP, port: 53 }
```

Ready-made patterns: default deny ingress → `podSelector: {}` + `policyTypes: [Ingress]` with no `ingress` rules.
Allow all ingress → `ingress: [{}]`.

## Exam pitfalls

- AND vs OR in `from`: `- namespaceSelector` and `podSelector` in the **same** list element = AND; separate `-` items = OR.
- A `podSelector` in `from` without a `namespaceSelector` = only the policy's own namespace.
- Namespaces carry the automatic label `kubernetes.io/metadata.name=<name>`.
- "Fix the access without changing the policies" tasks – the answer is usually to change the **Pod labels**.
- Ingress: `port.number` is the Service port; a wrong number = 502/404 from the controller.

## Self-check

1. A Service has endpoints, but `wget` returns `connection refused`. What do you check?
2. What is the difference between `port`, `targetPort` and `nodePort`?
3. Write from memory a default-deny policy for outgoing traffic, except DNS.
4. How do you express a `pathType: Exact` rule in `kubectl create ingress`?
5. Does a NetworkPolicy block traffic to a Pod from its own node? What does that depend on?

## Exercises
`5.01` Service • `5.02` Service troubleshooting • `5.03` Ingress • `5.04` NetworkPolicy • `5.05` NetworkPolicy troubleshooting • scenarios `S01`, `S02`

## Documentation
- https://kubernetes.io/docs/concepts/services-networking/service/
- https://kubernetes.io/docs/tasks/debug/debug-application/debug-service/
- https://kubernetes.io/docs/concepts/services-networking/ingress/
- https://kubernetes.io/docs/concepts/services-networking/network-policies/
- https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/
