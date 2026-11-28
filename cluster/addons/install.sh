#!/usr/bin/env bash
# Installs the add-ons the exercises need: metrics-server (kubectl top) and Traefik (Ingress controller).
# Note: ingress-nginx was retired by Kubernetes SIG Network (end of maintenance: March 2026),
# so the lab uses Traefik. The exam tests the Ingress resource, not a specific controller.
set -euo pipefail
. "$(dirname "$0")/../../scripts/env.sh"
ckad_ensure_kubeconfig
ckad_guard_context

helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/ >/dev/null 2>&1 || true
helm repo add traefik https://traefik.github.io/charts >/dev/null 2>&1 || true
helm repo update metrics-server traefik >/dev/null

echo "▶ metrics-server"
helm upgrade --install metrics-server metrics-server/metrics-server --version 3.14.0 \
  --namespace kube-system --set 'args={--kubelet-insecure-tls}' --wait

echo "▶ Traefik (IngressClass 'traefik', default)"
helm upgrade --install traefik traefik/traefik --version 43.0.0 \
  --namespace traefik --create-namespace \
  -f "$(dirname "$0")/traefik-values.yaml" --wait

echo "▶ Tools namespace for test probes"
kubectl create namespace ckad-tools --dry-run=client -o yaml | kubectl apply -f -

echo "✅ Add-ons installed. Ingress: http://localhost:8080 (Host header as given in the task)"
