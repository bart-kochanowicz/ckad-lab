#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

A="$CKAD_ANSWERS/1.01"
inspect() { docker image inspect ckad/hello:1.0 --format "$1" 2>/dev/null || podman image inspect ckad/hello:1.0 --format "$1" 2>/dev/null; }
has_label() { [ "$(inspect '{{index .Config.Labels "org.opencontainers.image.version"}}')" = "1.0" ]; }
has_port() { inspect '{{json .Config.ExposedPorts}}' | grep -q '8080/tcp'; }
has_user() { [ "$(inspect '{{.Config.User}}')" = "65534" ]; }
tar_ok() { tar -tf "$A/hello-1.0.tar" 2>/dev/null | grep -Eq '^(manifest.json|index.json)$'; }
pod_http() {
  ip="$(jp ex-1-01 pod/hello '{.status.podIP}')"
  [ -n "$ip" ] && http_ok ckad-tools "" "http://$ip:8080/" "CKAD lab"
}

section "1.01 Container image"
check "image has label org.opencontainers.image.version=1.0" has_label
check "image declares EXPOSE 8080" has_port
check "image runs as USER 65534" has_user
check "archive answers/1.01/hello-1.0.tar exists and contains a manifest" tar_ok
check "Pod hello uses image ckad/hello:1.0" jp_eq ex-1-01 pod/hello '{.spec.containers[0].image}' ckad/hello:1.0
check "Pod hello is Ready" pod_ready ex-1-01 hello
check -p 2 "Pod responds on :8080 with 'CKAD lab'" pod_http
summary
