#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s04-secure
SA=system:serviceaccount:$N:legacy-api
T='{.spec.template.spec'
no_plain_env() { ! jp $N deploy/legacy-api "$T.containers[0].env[*].name}" | grep -q DB_PASSWORD; }
secret_ok() { [ "$(kubectl -n $N get secret legacy-api-db -o jsonpath='{.data.db-password}' | base64 -d)" = hunter2 ]; }
file_ok() { [ "$(kubectl -n $N exec "$(live_pod $N app=legacy-api)" -- cat /etc/secrets/db-password 2>/dev/null)" = hunter2 ]; }
no_edit() { ! kubectl -n $N get rolebindings -o jsonpath='{range .items[*]}{.roleRef.name}{"\n"}{end}' | grep -qx edit; }
restricted() { # restricted DEPLOYMENT
  jp_match $N deploy/$1 "$T.securityContext.runAsNonRoot}$T.containers[0].securityContext.runAsNonRoot}" true &&
    jp_match $N deploy/$1 "$T.securityContext.seccompProfile.type}$T.containers[0].securityContext.seccompProfile.type}" RuntimeDefault &&
    jp_eq $N deploy/$1 "$T.containers[0].securityContext.allowPrivilegeEscalation}" false &&
    jp_eq $N deploy/$1 "$T.containers[0].securityContext.capabilities.drop[*]}" ALL
}
worker_uid() { [ "$(kubectl -n $N exec "$(live_pod $N app=legacy-worker)" -- id -u 2>/dev/null)" = 65534 ]; }
rolled() {
  r="$(jp $N deploy/$1 '{.spec.replicas}')"
  jp_eq $N deploy/$1 '{.status.updatedReplicas}/{.status.readyReplicas}/{.status.replicas}' "$r/$r/$r"
}
section "S04 A1 Secret"
check "no plain-text DB_PASSWORD in env" no_plain_env
check "Secret legacy-api-db contains the password" secret_ok
check -p 2 "/etc/secrets/db-password in the container contains the password" file_ok
section "S04 A2 RBAC"
check "RoleBinding to the edit role removed" no_edit
check "legacy-api: list configmaps" can_i $N $SA list configmaps
check "legacy-api: CANNOT create deployments" cannot_i $N $SA create deployments
check "legacy-api: CANNOT get secrets" cannot_i $N $SA get secrets
section "S04 A3 token"
check -p 2 "legacy-worker: automountServiceAccountToken=false" jp_eq $N deploy/legacy-worker "$T.automountServiceAccountToken}" false
section "S04 A4 SecurityContext"
check -p 2 "legacy-api complies with restricted" restricted legacy-api
check "legacy-api: nginx-unprivileged image, readOnlyRootFilesystem" jp_eq $N deploy/legacy-api "$T.containers[0].image}|$T.containers[0].securityContext.readOnlyRootFilesystem}" 'nginxinc/nginx-unprivileged:1.27-alpine|true'
check -p 2 "legacy-worker complies with restricted" restricted legacy-worker
check "legacy-worker runs as UID 65534" worker_uid
section "S04 A5 PSA"
check -p 2 "namespace: enforce=restricted" jp_eq - ns/$N '{.metadata.labels.pod-security\.kubernetes\.io/enforce}' restricted
check "legacy-api: rollout complete" rolled legacy-api
check "legacy-worker: rollout complete" rolled legacy-worker
summary
