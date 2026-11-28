# 01 – Application Design and Build (20%)

Scope: container images, choosing a workload, multi-container patterns, persistent and ephemeral volumes.

## 1. Container images

**Concepts:** an image = layers + configuration (`ENTRYPOINT`, `CMD`, `USER`, `EXPOSE`, `ENV`, `LABEL`). The OCI format
is shared by Docker, Podman and containerd – an image built with one tool runs on all of them.

```dockerfile
FROM busybox:1.36
LABEL org.opencontainers.image.version="1.0"
COPY index.html /www/index.html
USER 65534                     # non-root
EXPOSE 8080                    # documents the port (does not open it!)
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
```

```bash
docker build -t app:1.0 .                 # podman build -t app:1.0 .
docker save app:1.0 -o app.tar            # podman save --format docker-archive -o app.tar app:1.0
docker load -i app.tar
docker tag app:1.0 registry.local/app:1.0 && docker push registry.local/app:1.0
docker image inspect app:1.0 --format '{{.Config.User}} {{json .Config.ExposedPorts}}'
kind load docker-image app:1.0 --name ckad   # lab only: put the image onto the kind nodes
```

**K8s ↔ Dockerfile:** `command` overrides `ENTRYPOINT`, `args` overrides `CMD`.
`imagePullPolicy`: defaults to `Always` for the `latest` tag (or no tag), `IfNotPresent` for anything else.

## 2. Choosing a workload resource

| Need | Resource | Key fields |
|---|---|---|
| stateless service, scaling, rolling updates | **Deployment** | `replicas`, `strategy` |
| stable identity, a dedicated disk per replica | **StatefulSet** | `serviceName` (headless), `volumeClaimTemplates` |
| one Pod on every (selected) node | **DaemonSet** | `tolerations`, `nodeSelector` |
| a task that runs to completion, N times | **Job** | `completions`, `parallelism`, `backoffLimit`, `activeDeadlineSeconds`, `ttlSecondsAfterFinished` |
| a recurring task | **CronJob** | `schedule`, `concurrencyPolicy` (Allow/Forbid/Replace), `successfulJobsHistoryLimit`, `failedJobsHistoryLimit`, `suspend` |

```bash
k create deploy web --image=nginx:1.27-alpine --replicas=3 $do
k create job migrate --image=busybox:1.36 $do -- sh -c 'echo ok'
k create cronjob report --image=busybox:1.36 --schedule='*/15 * * * *' $do -- sh -c 'date'
k create job manual-run --from=cronjob/report       # run a CronJob by hand
# DaemonSet: generate a Deployment, change kind, remove replicas/strategy/status
```

A Job's Pod must have `restartPolicy: Never` or `OnFailure`.
Cron format: `min hour day-of-month month day-of-week` (`0 3 * * 1-5` = 3:00 on weekdays).

## 3. Multi-container patterns

| Pattern | Idea | Implementation |
|---|---|---|
| **init container** | prepare something *before* the app starts (migration, waiting for a dependency, fetching files) | `spec.initContainers` – run **sequentially**, each must succeed |
| **sidecar** | a helper process running *alongside* the app (logs, proxy, sync) | **native sidecar** (GA since 1.33): an entry in `initContainers` with `restartPolicy: Always` – starts before the app and does not block Job completion |
| **ambassador** | a proxy to the outside world (the app connects to `localhost`) | a sidecar running a proxy |
| **adapter** | normalizes the app's output (e.g. metrics/log format) | a sidecar reading a shared volume |

Containers in a Pod share the **network** (`localhost`) and can share **volumes**.

```yaml
spec:
  volumes:
  - name: logs
    emptyDir: {}
  initContainers:
  - name: log-shipper                 # native sidecar
    image: busybox:1.36
    restartPolicy: Always
    command: ["sh", "-c", "tail -F /var/log/app/app.log"]
    volumeMounts: [{ name: logs, mountPath: /var/log/app, readOnly: true }]
  containers:
  - name: app
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date >> /var/log/app/app.log; sleep 2; done"]
    volumeMounts: [{ name: logs, mountPath: /var/log/app }]
```

`k logs POD -c log-shipper`, `k exec -it POD -c app -- sh`. Status `Init:0/2` = waiting for init container #1.

## 4. Volumes

**Ephemeral** (live as long as the Pod): `emptyDir` (optionally `medium: Memory`, `sizeLimit`), `configMap`, `secret`,
`downwardAPI`, `projected`, generic ephemeral volume (`ephemeral.volumeClaimTemplate`).

**Persistent:** `PersistentVolume` (cluster-scoped, "the disk") ↔ `PersistentVolumeClaim` (namespaced, "the order").
A PVC binds to a PV when `storageClassName` and `accessModes` match and the PV capacity is ≥ the request.
With a `StorageClass` (e.g. `standard` in kind) the PV is created dynamically.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata: { name: pv1 }
spec:
  capacity: { storage: 1Gi }
  accessModes: ["ReadWriteOnce"]        # RWO, ROX, RWX, RWOP
  persistentVolumeReclaimPolicy: Retain # Retain | Delete
  storageClassName: manual
  hostPath: { path: /tmp/pv1 }
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: data }
spec:
  storageClassName: manual              # "" = only static PVs without a class
  accessModes: ["ReadWriteOnce"]
  resources: { requests: { storage: 500Mi } }
```

Pod: `volumes: [{ name: data, persistentVolumeClaim: { claimName: data } }]` + `volumeMounts`.

## Exam pitfalls

- PVC `Pending` → `k describe pvc` (no matching PV, wrong class, `WaitForFirstConsumer` waiting for a Pod).
- `EXPOSE` does not publish a port; in K8s what matters is the port the process **actually** listens on.
- An init container that never finishes (e.g. a loop with no exit condition) blocks the Pod forever.
- CronJob: Job fields live under `spec.jobTemplate.spec`, Pod fields under `spec.jobTemplate.spec.template.spec`.
- Saving an image to a file: the task usually demands a specific format/path – read carefully.

## Self-check (answer from memory, then check the docs)

1. How does `command` differ from `args`, and which Dockerfile instructions do they override?
2. How do you make a DaemonSet run on the control-plane node too?
3. A Job has `completions: 5`, `parallelism: 2`. How many Pods run at once, and how many run in total (with no failures)?
4. How do you define a native sidecar, and how does it differ from a second container in `containers`?
5. What happens to the data in an `emptyDir` when the container restarts? And when the Pod is deleted?

## Exercises
`1.01` image • `1.02` workloads • `1.03` init • `1.04` sidecar • `1.05` PV/PVC • `1.06` StatefulSet + emptyDir • scenario `S06`

## Documentation
- https://kubernetes.io/docs/concepts/workloads/
- https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/
- https://kubernetes.io/docs/concepts/workloads/pods/init-containers/
- https://kubernetes.io/docs/concepts/storage/persistent-volumes/
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-persistent-volume-storage/
