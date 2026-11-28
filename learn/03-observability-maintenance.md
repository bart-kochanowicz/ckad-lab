# 03 – Application Observability and Maintenance (15%)

Scope: API deprecations, probes, CLI monitoring, logs, debugging.

## 1. API deprecations

API versions move `alpha → beta → GA (v1)`. Beta versions get deprecated and then **removed**
(policy: a beta stays supported for at least 9 months / 3 releases after deprecation). After a cluster upgrade, a manifest with an old version
simply fails: `no matches for kind "CronJob" in version "batch/v1beta1"`.

| Resource | Old version | Removed in | Current | What else changed |
|---|---|---|---|---|
| Deployment, DaemonSet, ReplicaSet | `extensions/v1beta1`, `apps/v1beta1/2` | 1.16 | `apps/v1` | `spec.selector` is required |
| Ingress | `extensions/v1beta1`, `networking.k8s.io/v1beta1` | 1.22 | `networking.k8s.io/v1` | `pathType` required, `backend.service.name/port.number`, `ingressClassName` |
| CronJob | `batch/v1beta1` | 1.25 | `batch/v1` | – |
| PodDisruptionBudget | `policy/v1beta1` | 1.25 | `policy/v1` | an empty selector = all Pods |
| PodSecurityPolicy | `policy/v1beta1` | 1.25 | — (replaced by **Pod Security Admission**) | |
| HorizontalPodAutoscaler | `autoscaling/v2beta2` | 1.26 | `autoscaling/v2` | |

```bash
k api-resources                       # resources + group/version + short names + namespaced
k api-resources --api-group=apps
k api-versions                        # every served group/version
k explain ingress --api-version=networking.k8s.io/v1
k explain deploy.spec.strategy --recursive
k get deploy web -o yaml | grep apiVersion
# the server warns when you use deprecated APIs: "Warning: batch/v1beta1 CronJob is deprecated..."
```

## 2. Probes

| Probe | Question | Effect of failure |
|---|---|---|
| **startupProbe** | "has the app started yet?" | restart after `failureThreshold × periodSeconds`; the other probes are disabled until it succeeds |
| **livenessProbe** | "is it alive (not hung)?" | **container restart** |
| **readinessProbe** | "can it take traffic?" | **removed from the Service endpoints** (no restart) |

Mechanisms: `httpGet` (status 200–399), `tcpSocket`, `exec` (exit code 0), `grpc`.

```yaml
startupProbe:
  httpGet: { path: /healthz, port: 8080 }
  periodSeconds: 2
  failureThreshold: 30          # up to 60 s to start
livenessProbe:
  httpGet: { path: /healthz, port: 8080 }
  periodSeconds: 10
  failureThreshold: 3
readinessProbe:
  exec: { command: ["cat", "/tmp/ready"] }
  initialDelaySeconds: 3
  periodSeconds: 5
  timeoutSeconds: 1
  successThreshold: 1
```

## 3. Monitoring with built-in tools

```bash
k top node                                    # needs metrics-server
k top pod -A --sort-by=cpu|memory [--containers]
k get pods -o wide -w                          # node, IP, watch for changes
k get events -A --sort-by=.metadata.creationTimestamp
k events -n NS --for pod/web                   # events about one specific object
k describe pod web                             # container state + Events at the end
k get pod web -o jsonpath='{.status.containerStatuses[*].restartCount}'
```

## 4. Container logs

```bash
k logs POD [-c CONTAINER] [--all-containers]
k logs POD -p                       # --previous: the previous (terminated) instance – key for CrashLoopBackOff
k logs POD -f --tail=50 --since=10m --timestamps
k logs deploy/web                   # one of the Deployment's Pods
k logs -l app=web --prefix          # every Pod with the label
```

## 5. Debugging – status cheat sheet

| Status | Typical cause | Where to look |
|---|---|---|
| `Pending` | not enough resources on the nodes, unbound PVC, taint, nodeSelector | `k describe pod` → Events |
| `ImagePullBackOff` / `ErrImagePull` | typo in the image/tag, no access (imagePullSecrets) | Events |
| `CreateContainerConfigError` | missing ConfigMap/Secret or key | Events |
| `CrashLoopBackOff` | the app exits with an error, wrong `command`, liveness kills the container | `k logs -p`, `lastState` |
| `OOMKilled` | memory limit exceeded | `k get pod -o yaml` → `lastState.terminated.reason` |
| `Running`, but `0/1 READY` | the readinessProbe fails | Events: `Readiness probe failed` |
| Running and Ready, but the Service does not work | selector/targetPort/NetworkPolicy | `k get endpointslices`, chapter 05 |

```bash
k exec -it POD -- sh                                     # when the image has a shell
k debug -it POD --image=busybox:1.36 --target=CONTAINER  # ephemeral container (image without a shell)
k debug POD -it --copy-to=web-debug --container=app -- sh   # a copy of the Pod with a different command
k run tmp --rm -it --image=busybox:1.36 --restart=Never -- wget -qO- http://svc.ns
k port-forward svc/web 8080:80
```

## Exam pitfalls

- A liveness probe pointing at the wrong port = endless restarts. A readiness probe on the wrong path = no endpoints.
- `k logs` without `-p` after a restart shows the logs of the **new** instance – the error is often in the previous one.
- `kubectl top` shows data with a ~1 min delay after a Pod starts.
- "Write to a file" tasks – check that the file contains exactly what was asked (e.g. only the Pod name).

## Self-check

1. How does the effect of a liveness failure differ from a readiness failure?
2. Why have a startupProbe when there is `initialDelaySeconds`?
3. How do you find the API version in which the cluster serves `HorizontalPodAutoscaler`?
4. A Pod is in `CrashLoopBackOff`. Which three commands do you run first?
5. How do you look inside a container built from a distroless image (no shell)?

## Exercises
`3.01` deprecations • `3.02` probes • `3.03` debugging probes • `3.04` top/logs/events • `3.05` debugging workloads • scenarios `S02`, `S05`

## Documentation
- https://kubernetes.io/docs/reference/using-api/deprecation-guide/
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/
- https://kubernetes.io/docs/tasks/debug/debug-application/
- https://kubernetes.io/docs/reference/kubectl/quick-reference/
