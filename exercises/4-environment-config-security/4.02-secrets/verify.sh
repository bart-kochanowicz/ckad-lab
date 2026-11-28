#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-02
dec() { jp $N "secret/$1" "{.data.$2}" | base64 -d 2>/dev/null; }
creds_ok() { [ "$(dec db-credentials username)" = admin ] && [ "$(dec db-credentials password)" = S3cr3tPass ]; }
regcred_ok() { jp_eq $N secret/regcred '{.type}' kubernetes.io/dockerconfigjson && dec regcred '\.dockerconfigjson' | grep -q registry.example.com; }
file_ok() { [ "$(kubectl -n $N exec db-client -- cat /etc/db-creds/password 2>/dev/null)" = S3cr3tPass ]; }
env_ok() { kubectl -n $N exec db-client -- env 2>/dev/null | grep -qx DB_USER=admin; }
section "4.02 Secret"
check "db-credentials: username=admin, password=S3cr3tPass" creds_ok
check "regcred: type kubernetes.io/dockerconfigjson for registry.example.com" regcred_ok
check "Pod db-client is Ready" pod_ready $N db-client
check "DB_USER=admin (secretKeyRef)" env_ok
check "/etc/db-creds/password contains the password" file_ok
check "Secret volume: defaultMode 0400" jp_eq $N pod/db-client '{.spec.volumes[?(@.secret.secretName=="db-credentials")].secret.defaultMode}' 256
check "mount is read-only" jp_eq $N pod/db-client '{.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/db-creds")].readOnly}' true
check "imagePullSecrets: regcred" jp_eq $N pod/db-client '{.spec.imagePullSecrets[0].name}' regcred
check "token.txt = the decoded token" file_eq "$CKAD_ANSWERS/4.02/token.txt" ckad-rocks-2026
summary
