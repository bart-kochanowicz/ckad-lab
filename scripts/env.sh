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
  if kind get kubeconfig --name "$CKAD_CLUSTER" >"$tmp" 2>/dev/null; then
    # Keep the existing file when the API endpoint and the context are unchanged, so a namespace set with
    # `kubectl config set-context --current --namespace=...` (alias kn) survives.
    if [ -s "$CKAD_KUBECONFIG" ] && [ "$(grep 'server:' "$tmp")" = "$(grep 'server:' "$CKAD_KUBECONFIG")" ] &&
      grep -qx "current-context: $CKAD_CONTEXT" "$CKAD_KUBECONFIG"; then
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

# ckad_main_root – the main checkout of this repository (differs from CKAD_ROOT inside a git worktree)
ckad_main_root() {
  local common
  if ! common="$(git -C "$CKAD_ROOT" rev-parse --git-common-dir 2>/dev/null)"; then
    echo "$CKAD_ROOT"
    return 0
  fi
  case "$common" in
    /*) ;;
    *) common="$CKAD_ROOT/$common" ;;
  esac
  (cd "$common/.." 2>/dev/null && pwd -P) || echo "$CKAD_ROOT"
}

# ckad_link_shared_progress – progress/ is gitignored (never committed, the repo is public), so inside a git worktree
# its contents are symlinked to the main checkout's progress/; otherwise they would be lost with the worktree.
# Local state found in a worktree is moved to the main checkout unless the main checkout already has its own.
ckad_link_shared_progress() {
  local main here item
  main="$(ckad_main_root)"
  here="$(cd "$CKAD_ROOT" && pwd -P)"
  [ "$main" = "$here" ] && return 0
  mkdir -p "$main/progress" "$here/progress" || return 0
  for item in coach exams history.csv; do
    [ -L "$here/progress/$item" ] && continue
    if [ -e "$here/progress/$item" ]; then
      if [ -e "$main/progress/$item" ]; then
        echo "⚠️  progress/$item exists both here and in $main/progress – merge it by hand, then delete the local copy." >&2
        continue
      fi
      mv "$here/progress/$item" "$main/progress/$item" || continue
    fi
    case "$item" in
      *.csv) ;;
      *) mkdir -p "$main/progress/$item" ;;
    esac
    ln -s "$main/progress/$item" "$here/progress/$item"
  done
}
