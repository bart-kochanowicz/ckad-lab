# 5.03 Ingress: host/path rules and fixing a broken Ingress

**Domain:** Services and Networking • **Namespace:** `ex-5-03` • **Time:** ~10 min

## Context
Namespace `ex-5-03` runs Service **`shop-web`** (port 80, responds `WEB`) and **`shop-api`** (port 8080, responds `API`).
The Ingress controller in this lab is Traefik (IngressClass `traefik`), reachable from your machine at `http://localhost:8080`.

## Task
1. Create Ingress **`shop`** (class `traefik`) for host `shop.ckad.local`:
   - path `/` (Prefix) → `shop-web:80`,
   - path `/api` (Prefix) → `shop-api:8080`.
2. Ingress **`legacy`** (migrated from a cluster that used ingress-nginx) does not work. Fix it so that host
   `legacy.ckad.local` routes traffic to `shop-web:80` through the lab's controller.
3. Test it: `curl -H "Host: shop.ckad.local" http://localhost:8080/api/orders`.

## Criteria (checked by `ckad check 5.03`)
- `shop.ckad.local/` → `WEB`, `shop.ckad.local/api` and `/api/orders` → `API`.
- `legacy.ckad.local/` → `WEB`; both Ingresses have `ingressClassName: traefik`.

<details>
<summary>💡 Hint</summary>

`k create ingress shop --class=traefik --rule="shop.ckad.local/*=shop-web:80" --rule="shop.ckad.local/api*=shop-api:8080"`
(a trailing `*` = `pathType: Prefix`). `k describe ingress legacy` shows a backend that does not exist;
`k get ingressclass` lists the classes that really exist.
In the exam you usually test with `curl` from a node or from a Pod.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/services-networking/ingress/
