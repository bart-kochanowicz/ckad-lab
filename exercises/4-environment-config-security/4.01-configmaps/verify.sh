#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-01
envs() { kubectl -n $N exec app -- env 2>/dev/null; }
env_ok() {
  e="$(envs)"
  printf '%s\n' "$e" | grep -qx APP_MODE=production && printf '%s\n' "$e" | grep -qx APP_PORT=8080 && printf '%s\n' "$e" | grep -qx MODE=production
}
http_cm() {
  ip="$(jp $N pod/app '{.status.podIP}')"
  [ -n "$ip" ] && http_ok ckad-tools "" "http://$ip:8080/" 'configmap works'
}
section "4.01 ConfigMap"
check "app-config: APP_MODE=production, APP_PORT=8080" jp_eq $N cm/app-config '{.data.APP_MODE}/{.data.APP_PORT}' 'production/8080'
check "nginx-conf has the key default.conf" jp_match $N cm/nginx-conf '{.data.default\.conf}' 'listen 8080'
check "Pod app uses envFrom with app-config" jp_eq $N pod/app '{.spec.containers[0].envFrom[0].configMapRef.name}' app-config
check "Pod app: MODE from configMapKeyRef app-config/APP_MODE" jp_eq $N pod/app '{.spec.containers[0].env[?(@.name=="MODE")].valueFrom.configMapKeyRef.key}' APP_MODE
check "variables APP_MODE, APP_PORT, MODE are visible in the container" env_ok
check -p 2 "nginx responds 'configmap works' on :8080" http_cm
summary
