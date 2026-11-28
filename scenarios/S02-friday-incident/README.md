# S02 – Friday incident: the shop is down

**Type:** troubleshooting, multiple domains • **Namespace:** `s02-shop` • **Time:** ~25 min • **Points:** 16

## Story
Friday, 4:40 PM. After a "small manifest refactor" the shop stopped working. You have these tickets:

- 🔴 **INC-101** "`http://shop.ckad.local` returns an error" (Ingress → Service `catalog` → Deployment `catalog`, podinfo on port 9898).
- 🔴 **INC-102** "Deployment `cart` does not start at all." The team says Secret `cart-secrets` is correct and **must not be changed**.
- 🟠 **INC-103** "`checkout` should have 3 replicas but has 1." The platform team agreed to raise the Pod limit
  in the namespace to **10**.

## Tasks
1. **(6 pts)** Fix INC-101: `curl -H "Host: shop.ckad.local" http://localhost:8080/` must return podinfo JSON,
   and both `catalog` Pods must be Ready. (There are several faults, on different layers.)
2. **(4 pts)** Fix INC-102. Save to `answers/S02/cart-error.txt` the status (`STATUS` from `kubectl get pods`) you
   saw before the fix.
3. **(4 pts)** Fix INC-103.
4. **(2 pts)** In the end, every Deployment in `s02-shop` must have all of its replicas ready.

<details>
<summary>💡 Hints</summary>

Method: from the outside in – Ingress (`k describe ingress`) → Service (selector, ports, endpoints)
→ Pods (probes, events). Quota: `k describe quota`; reasons for missing Pods: `k describe rs`.
</details>
