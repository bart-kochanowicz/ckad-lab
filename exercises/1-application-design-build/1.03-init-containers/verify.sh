#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-1-03
content_ok() {
  ip="$(jp $N pod/web '{.status.podIP}')"
  [ -n "$ip" ] && http_ok ckad-tools "" "http://$ip/" "Prepared by init"
}
section "1.03 Init containers"
check "init containers: wait-for-db, init-content (in this order)" jp_eq $N pod/web '{.spec.initContainers[*].name}' "wait-for-db init-content"
check "volume content is an emptyDir" jp_match $N pod/web '{.spec.volumes[?(@.name=="content")].emptyDir}' '.'
check "nginx mounts content at /usr/share/nginx/html" jp_eq $N pod/web '{.spec.containers[0].volumeMounts[?(@.name=="content")].mountPath}' /usr/share/nginx/html
check "Service db exists" exists $N svc/db
check "Pod web is Ready" pod_ready $N web
check -p 2 "nginx serves the content written by the init container" content_ok
summary
