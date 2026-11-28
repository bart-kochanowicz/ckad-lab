# shellcheck shell=bash
# Shared lab environment settings.
# ISOLATION: the lab ALWAYS uses its own kubeconfig file (.kube/ckad.kubeconfig),
# so no command from this repository can touch your other clusters (e.g. production ones).

if [ -z "${CKAD_ROOT:-}" ]; then
  CKAD_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")/.." && pwd)"
fi
export CKAD_ROOT
export CKAD_CLUSTER="${CKAD_CLUSTER:-ckad}"
export CKAD_CONTEXT="kind-${CKAD_CLUSTER}"
export CKAD_KUBECONFIG="${CKAD_ROOT}/.kube/ckad.kubeconfig"
export CKAD_ANSWERS="${CKAD_ROOT}/answers"
export KUBECONFIG="${CKAD_KUBECONFIG}"

ckad_ensure_kubeconfig() {
  # Regenerated when the cluster was recreated (the API port changes).
  local tmp="${CKAD_KUBECONFIG}.tmp"
  mkdir -p "$(dirname "$CKAD_KUBECONFIG")"
  if kind get kubeconfig --name "$CKAD_CLUSTER" > "$tmp" 2>/dev/null; then
    # Keep the existing file when the API endpoint and the context are unchanged, so a namespace set with
    # `kubectl config set-context --current --namespace=...` (alias kn) survives.
    if [ -s "$CKAD_KUBECONFIG" ] && [ "$(grep 'server:' "$tmp")" = "$(grep 'server:' "$CKAD_KUBECONFIG")" ] \
       && grep -qx "current-context: $CKAD_CONTEXT" "$CKAD_KUBECONFIG"; then
      rm -f "$tmp"
    else
      mv "$tmp" "$CKAD_KUBECONFIG"
      chmod 600 "$CKAD_KUBECONFIG"
    fi
  else
    rm -f "$tmp"
    echo "❌ kind cluster '$CKAD_CLUSTER' not found. Run: make cluster-up" >&2
    return 1
  fi
}

ckad_guard_context() {
  local ctx
  ctx="$(kubectl config current-context 2>/dev/null || true)"
  if [ "$ctx" != "$CKAD_CONTEXT" ]; then
    echo "❌ Safety guard: the current context is '$ctx', expected '$CKAD_CONTEXT'. Aborting." >&2
    return 1
  fi
}
