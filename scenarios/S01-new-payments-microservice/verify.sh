#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s01-payments
C='{.spec.template.spec.containers[0]'
envs_ok() {
  jp_eq $N deploy/payments "$C.envFrom[*].configMapRef.name}" payments-config &&
    jp_eq $N deploy/payments "$C.envFrom[*].secretRef.name}" payments-secret
}
secret_ok() { [ "$(jp $N secret/payments-secret '{.data.API_KEY}' | base64 -d)" = pk_test_123 ]; }
res_ok() { jp_eq $N deploy/payments "$C.resources.requests.cpu}/$C.resources.requests.memory}/$C.resources.limits.cpu}/$C.resources.limits.memory}" '50m/32Mi/200m/64Mi'; }
probes_ok() { jp_eq $N deploy/payments "$C.readinessProbe.tcpSocket.port}|$C.livenessProbe.httpGet.path}:$C.livenessProbe.httpGet.port}" '8080|/:8080'; }
sec_ok() { jp_eq $N deploy/payments "$C.securityContext.readOnlyRootFilesystem}" true; }
section "S01 payments"
check -p 2 "ConfigMap payments-config" jp_eq $N cm/payments-config '{.data.CURRENCY}|{.data.LEDGER_URL}' 'PLN|http://ledger'
check -p 2 "Secret payments-secret: API_KEY" secret_ok
check -p 2 "ServiceAccount payments without token automounting" jp_eq $N sa/payments '{.automountServiceAccountToken}' false
check -p 2 "Deployment payments: 3 ready replicas" deploy_ready $N payments 3
check "envFrom: payments-config and payments-secret" envs_ok
check "serviceAccountName: payments" jp_eq $N deploy/payments '{.spec.template.spec.serviceAccountName}' payments
check "requests/limits match the requirements" res_ok
check "probes: readiness tcp 8080, liveness GET / 8080" probes_ok
check "readOnlyRootFilesystem: true" sec_ok
check -p 2 "Service payments 80→8080 responds (from an app=checkout Pod)" http_ok $N "app=checkout" "http://payments" payments-ok
check -p 2 "Ingress payments.ckad.local → payments-ok" ingress_ok payments.ckad.local / payments-ok
check -p 2 "NetworkPolicy payments-ingress exists and selects app=payments" jp_eq $N netpol/payments-ingress '{.spec.podSelector.matchLabels.app}' payments
check -p 2 "traffic from another namespace (ckad-tools) is blocked" http_blocked ckad-tools "" "http://payments.$N"
summary
