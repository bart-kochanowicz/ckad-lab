# 04 – Application Environment, Configuration and Security (25%)

The largest domain. Scope: CRDs and operators, authentication/authorization/admission, requests/limits/quotas,
ConfigMaps, Secrets, ServiceAccounts, SecurityContext.

## 1. Extending Kubernetes: CRDs and operators

A **CRD** (CustomResourceDefinition) registers a new resource type in the API (e.g. `Backup`). An **operator** = a CRD + a controller
(usually a Deployment) that watches those resources and drives the world towards the state in `spec` (the reconciliation loop).

```bash
k get crd
k api-resources --api-group=stable.example.com
k explain backup.spec                    # schema from the CRD (openAPIV3Schema)
k get backups -A                         # or the short name: k get bk
```

```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: websites.web.example.com        # MUST be <plural>.<group>
spec:
  group: web.example.com
  scope: Namespaced                     # or Cluster
  names: { plural: websites, singular: website, kind: Website, shortNames: [ws] }
  versions:
  - name: v1
    served: true
    storage: true                       # exactly one storage version
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: ["domain"]
            properties:
              domain: { type: string }
              replicas: { type: integer, minimum: 1 }
```

## 2. Authentication, authorization, admission

Every API request goes through: **Authentication** (who are you: certificate, token, OIDC) →
**Authorization** (are you allowed: RBAC, Node) → **Admission** (mutating → validating) → etcd.

**Kubeconfig:** `clusters` + `users` + `contexts` (cluster + user + namespace).
```bash
k config get-contexts
k config use-context NAME
k config set-context --current --namespace=app
k config view --minify
```

**RBAC:** `Role`/`ClusterRole` (what: `apiGroups`, `resources`, `verbs`) + `RoleBinding`/`ClusterRoleBinding` (to whom).
A RoleBinding can reference a ClusterRole – the permissions then apply only in the binding's namespace.

```bash
k create role pod-reader --verb=get,list,watch --resource=pods,pods/log
k create rolebinding pr --role=pod-reader --serviceaccount=NS:SA      # or --user= / --group=
k create clusterrole node-reader --verb=get,list --resource=nodes
k auth can-i list pods -n NS --as=system:serviceaccount:NS:SA
k auth can-i --list -n NS --as=system:serviceaccount:NS:SA
```

**Admission controllers** (enabled in the API server): among others `NamespaceLifecycle`, `LimitRanger`, `ResourceQuota`,
`ServiceAccount`, `PodSecurity`, `MutatingAdmissionWebhook`, `ValidatingAdmissionWebhook`, `ValidatingAdmissionPolicy`.
On a kubeadm cluster the list is in `/etc/kubernetes/manifests/kube-apiserver.yaml` (`--enable-admission-plugins`).

**Pod Security Admission** (replaced PodSecurityPolicy, removed in 1.25) – namespace labels:
```bash
k label ns app pod-security.kubernetes.io/enforce=restricted   # privileged | baseline | restricted
k label ns app pod-security.kubernetes.io/warn=restricted pod-security.kubernetes.io/audit=restricted
```
The `restricted` profile requires, among others: `runAsNonRoot: true`, `allowPrivilegeEscalation: false`,
`capabilities.drop: ["ALL"]`, `seccompProfile.type: RuntimeDefault` (or Localhost), no hostPath/hostNetwork/privileged.
PSA evaluates **newly created** Pods – existing ones keep running.

**ValidatingAdmissionPolicy** (GA in 1.30) – validation rules in CEL without a webhook; a policy only takes effect with a **binding**.

## 3. Requests, limits, LimitRange, ResourceQuota

- **requests** – the guaranteed minimum, used by the **scheduler**.
- **limits** – the maximum: CPU is throttled, exceeding memory = **OOMKilled**.
- Units: CPU `500m` = 0.5 core; memory `128Mi` (binary) vs `128M` (decimal).
- **QoS**: `Guaranteed` (requests = limits for CPU and memory in every container), `Burstable`, `BestEffort` (nothing set).

```yaml
resources:
  requests: { cpu: 100m, memory: 128Mi }
  limits:   { cpu: 500m, memory: 256Mi }
```

- **LimitRange** (namespace) – default `default`/`defaultRequest` and `min`/`max` per container.
- **ResourceQuota** (namespace) – totals for the namespace (`requests.cpu`, `limits.memory`, `pods`, `count/deployments.apps`…).
  If a quota covers CPU/memory, **every** Pod must have the matching requests/limits (or get them from a LimitRange).

```bash
k set resources deploy web --requests=cpu=100m,memory=128Mi --limits=cpu=500m,memory=256Mi
k create quota q --hard=pods=10,requests.cpu=2,limits.memory=4Gi
k describe quota; k describe limitrange
```

## 4. ConfigMap

```bash
k create cm app --from-literal=MODE=prod --from-file=app.conf --from-file=key=file --from-env-file=.env
```
```yaml
envFrom:
- configMapRef: { name: app }            # every key as a variable
env:
- name: MODE
  valueFrom: { configMapKeyRef: { name: app, key: MODE } }
volumes:
- name: conf
  configMap:
    name: app
    items: [{ key: app.conf, path: app.conf }]   # optional: selected keys only
```
When a ConfigMap changes: files in the volume update (with a delay; **not** with `subPath`), environment variables do **not**
(you need a restart: `k rollout restart`).

## 5. Secret

```bash
k create secret generic db --from-literal=password=S3cr3t
k create secret tls web-tls --cert=tls.crt --key=tls.key
k create secret docker-registry regcred --docker-server=reg.io --docker-username=u --docker-password=p
k get secret db -o jsonpath='{.data.password}' | base64 -d
```
```yaml
env:
- name: DB_PASS
  valueFrom: { secretKeyRef: { name: db, key: password } }
volumes:
- name: creds
  secret: { secretName: db, defaultMode: 0400 }      # -o yaml shows 256 (decimal)
imagePullSecrets:
- name: regcred
```
`data` = base64, `stringData` = plain text (turned into `data` on write). Base64 is an encoding, not encryption –
restrict access to Secrets with RBAC. Mounting as a file is safer than an environment variable.

## 6. ServiceAccount

The identity of the processes in a Pod. Every namespace has a `default` SA, and its token is mounted at
`/var/run/secrets/kubernetes.io/serviceaccount/` (projected, short-lived).

```bash
k create sa bot
k set serviceaccount deploy/web bot
k create token bot --duration=1h          # a token on demand (since 1.24 SAs no longer get a token Secret automatically)
```
Disable the token: `automountServiceAccountToken: false` on the SA **or** in the Pod `spec` (the Pod wins).

## 7. SecurityContext and capabilities

```yaml
spec:
  securityContext:                 # Pod level – applies to every container
    runAsUser: 1000
    runAsGroup: 3000
    fsGroup: 2000                  # group owner of volumes (Pod only)
    runAsNonRoot: true
    seccompProfile: { type: RuntimeDefault }
  containers:
  - name: app
    securityContext:               # container level – overrides the Pod
      allowPrivilegeEscalation: false
      readOnlyRootFilesystem: true # container only; provide writable dirs with emptyDir
      privileged: false
      capabilities:                # container only
        drop: ["ALL"]
        add: ["NET_BIND_SERVICE"]
```
Check: `k exec POD -- id`, `k exec POD -- touch /x` (read-only → error).

## Exam pitfalls

- A CRD name must be `<plural>.<group>`.
- `can-i` for a ServiceAccount: `--as=system:serviceaccount:<ns>:<name>` (the full form!).
- A quota without a LimitRange → Pods without `resources` are rejected (`must specify limits.cpu...`) – the Deployment has 0 Pods,
  and the error shows up in `k describe rs` / events, not on the Deployment.
- `runAsNonRoot: true` + an image whose user is root (e.g. `nginx`) = `CreateContainerConfigError`.
- `defaultMode` in YAML is an octal number with a leading 0 (`0400`); in JSON it must be decimal (`256`).

## Self-check

1. List the order of the stages an API request goes through in the API server.
2. How does a RoleBinding to a ClusterRole differ from a ClusterRoleBinding?
3. A Pod has requests = limits for CPU only. Which QoS class is it?
4. How do you make a ConfigMap change visible to an application that reads environment variables?
5. Which SecurityContext fields exist only at container level, and which only at Pod level?

## Exercises
`4.01` ConfigMap • `4.02` Secret • `4.03` resources/quota • `4.04` SA/RBAC • `4.05` SecurityContext • `4.06` CRD •
`4.07` PSA • `4.08` RBAC analysis • `4.09` ValidatingAdmissionPolicy • scenarios `S01`, `S04`

## Documentation
- https://kubernetes.io/docs/tasks/extend-kubernetes/custom-resources/custom-resource-definitions/
- https://kubernetes.io/docs/concepts/extend-kubernetes/operator/
- https://kubernetes.io/docs/concepts/security/controlling-access/
- https://kubernetes.io/docs/reference/access-authn-authz/rbac/
- https://kubernetes.io/docs/concepts/security/pod-security-standards/
- https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/
- https://kubernetes.io/docs/concepts/configuration/configmap/
- https://kubernetes.io/docs/concepts/configuration/secret/
- https://kubernetes.io/docs/tasks/configure-pod-container/security-context/
