# 4.01 ConfigMap: literals, files, env, envFrom and volumes

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-01` • **Time:** ~8 min

## Task
1. Create ConfigMap **`app-config`** with the literals `APP_MODE=production` and `APP_PORT=8080`.
2. Create ConfigMap **`nginx-conf`** from the file `answers/4.01/default.conf` (key `default.conf`).
3. Create Pod **`app`** (`nginx:1.27-alpine`) that:
   - loads **all** keys of `app-config` as environment variables,
   - has an additional variable `MODE` taken from key `APP_MODE` of ConfigMap `app-config`,
   - mounts `nginx-conf` as a volume at `/etc/nginx/conf.d`.

## Criteria (checked by `ckad check 4.01`)
- The ConfigMaps have the correct data; the Pod has the variables `APP_MODE`, `APP_PORT`, `MODE`.
- nginx in the Pod responds on port 8080 with `configmap works`.

<details>
<summary>💡 Hint</summary>

`k create cm NAME --from-literal=K=V --from-file=FILE`, in the Pod: `envFrom[].configMapRef`,
`env[].valueFrom.configMapKeyRef`, `volumes[].configMap`. Changing a ConfigMap updates the files
in the volume (with a delay), but **not** environment variables.
</details>

## Documentation
- https://kubernetes.io/docs/tasks/configure-pod-container/configure-pod-configmap/
