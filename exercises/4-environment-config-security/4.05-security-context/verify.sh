#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-05
P='{.spec.template.spec.securityContext'
C='{.spec.template.spec.containers[0].securityContext'
pod() { live_pod $N app=secure-app; }
uid_ok() { [ "$(kubectl -n $N exec "$(pod)" -- id -u 2>/dev/null)" = 101 ]; }
# /etc/nginx/conf.d is owned by UID 101 in this image, so only readOnlyRootFilesystem can make this fail
ro_ok() { ! kubectl -n $N exec "$(pod)" -- touch /etc/nginx/conf.d/ckad-test >/dev/null 2>&1; }
http_sa() { http_ok ckad-tools "" "http://$(jp $N pod/"$(pod)" '{.status.podIP}'):8080/" 'nginx'; }
section "4.05 SecurityContext"
check "Pod: runAsUser/runAsGroup/fsGroup = 101" jp_eq $N deploy/secure-app "$P.runAsUser}/$P.runAsGroup}/$P.fsGroup}" '101/101/101'
check "Pod: runAsNonRoot=true, seccomp RuntimeDefault" jp_eq $N deploy/secure-app "$P.runAsNonRoot}/$P.seccompProfile.type}" 'true/RuntimeDefault'
check "container: allowPrivilegeEscalation=false, readOnlyRootFilesystem=true" jp_eq $N deploy/secure-app "$C.allowPrivilegeEscalation}/$C.readOnlyRootFilesystem}" 'false/true'
check "container: capabilities drop ALL, add NET_BIND_SERVICE" jp_eq $N deploy/secure-app "$C.capabilities.drop[*]}/$C.capabilities.add[*]}" 'ALL/NET_BIND_SERVICE'
check "Deployment is ready" deploy_ready $N secure-app
check "the process runs as UID 101" uid_ok
check "the container filesystem is read-only" ro_ok
check "the application responds on 8080" http_sa
summary
