# S01 – New "payments" microservice on a locked-down platform

**Type:** greenfield, multiple domains • **Namespace:** `s01-payments` • **Time:** ~25 min • **Points:** 21

## Story
You are a developer on the payments team. The platform team prepared namespace `s01-payments`, where:
- the **`restricted` Pod Security Standard** is enforced,
- a **ResourceQuota** is active – every container must have CPU/memory requests and limits,
- a `ledger` service is already running, which payments will talk to.

You have to deploy the new service from scratch. Image: `hashicorp/http-echo:1.0`
(arguments `-text=payments-ok -listen=:8080`; the process can run as UID 65532).

## Tasks
1. **(2 pts)** ConfigMap `payments-config`: `CURRENCY=PLN`, `LEDGER_URL=http://ledger`.
2. **(2 pts)** Secret `payments-secret`: `API_KEY=pk_test_123`.
3. **(2 pts)** ServiceAccount `payments` with token automounting disabled.
4. **(7 pts)** Deployment `payments` (Pod label `app=payments`), 3 replicas:
   - all keys of `payments-config` and `payments-secret` as environment variables,
   - ServiceAccount `payments`,
   - requests `cpu: 50m, memory: 32Mi`, limits `cpu: 200m, memory: 64Mi`,
   - readinessProbe `tcpSocket` 8080, livenessProbe `httpGet /` 8080,
   - compliant with `restricted`, plus `readOnlyRootFilesystem: true`.
5. **(2 pts)** Service `payments` (ClusterIP, 80 → 8080).
6. **(2 pts)** Ingress `payments` (class `traefik`), host `payments.ckad.local`, `/` → `payments:80`.
7. **(4 pts)** NetworkPolicy `payments-ingress`: allows traffic into the `app=payments` Pods **only** from the
   Ingress controller's namespace (`traefik`) and from `app=checkout` Pods in `s01-payments`.

## Verification
`ckad check S01` – among other things it tests real traffic through the Ingress and blocking from other namespaces.

<details>
<summary>💡 Hints</summary>

- Read the rejection messages first: `k -n s01-payments get events`, `k describe rs`.
- Every namespace has the automatic label `kubernetes.io/metadata.name=<name>` – handy in a `namespaceSelector`.
- `curl -H "Host: payments.ckad.local" http://localhost:8080/`
</details>
