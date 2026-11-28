#!/usr/bin/env bash
# doctor – checks that the workstation has every tool the lab needs, and that each one actually RUNS.
# `which tool` is not enough: a version-manager shim (e.g. aqua) can exist without the package installed.
# Compatible with bash 3.2 (macOS).
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

# Probe the REAL tools: drop the repo's bin/ (lab wrappers kubectl/helm/ckad) from PATH, e.g. under direnv.
repo_bin="$(cd "$ROOT/bin" && pwd -P)"
clean_path=""
old_ifs="$IFS"; IFS=:
for p in $PATH; do
  [ -n "$p" ] || continue
  [ "$(cd "$p" 2>/dev/null && pwd -P)" = "$repo_bin" ] && continue
  clean_path="${clean_path:+$clean_path:}$p"
done
IFS="$old_ifs"
export PATH="$clean_path"
G=$'\033[32m'; R=$'\033[31m'; Y=$'\033[33m'; B=$'\033[1m'; D=$'\033[2m'; N=$'\033[0m'
missing_required=0
missing_optional=0

# probe NAME required|optional "why" command...
probe() {
  local name="$1" kind="$2" why="$3" out
  shift 3
  if out="$("$@" 2>&1)"; then
    printf '  %s✔%s %-11s %s%s%s\n' "$G" "$N" "$name" "$D" "$(printf '%s' "$out" | head -1 | cut -c1-60)" "$N"
    return 0
  fi
  if [ "$kind" = required ]; then
    printf '  %s✘%s %-11s %smissing or not runnable%s – %s\n' "$R" "$N" "$name" "$R" "$N" "$why"
    missing_required=$((missing_required + 1))
  else
    printf '  %s–%s %-11s %snot installed (optional)%s – %s\n' "$Y" "$N" "$name" "$Y" "$N" "$why"
    missing_optional=$((missing_optional + 1))
  fi
  # show why it failed (e.g. "Cannot connect to the Docker daemon"), and blame a shim only when it is one
  printf '              %s%s%s\n' "$D" "$(printf '%s' "$out" | sed 's/\x1b\[[0-9;]*m//g' | grep -v '^[[:space:]]*$' | head -1 | cut -c1-110)" "$N"
  if printf '%s' "$out" | grep -qiE 'aqua|command is not found'; then
    printf '              %s"%s" at %s is a version-manager shim without the package – see learn/setup.md, section 3%s\n' \
      "$D" "$name" "$(command -v "$name")" "$N"
  fi
  return 1
}

yq_is_mikefarah() { yq --version 2>&1 | grep -q 'mikefarah'; }

printf '\n%sRequired%s\n' "$B" "$N"
probe docker  required "container runtime for kind"  docker version --format 'client {{.Client.Version}}, server {{.Server.Version}}'
probe kind    required "runs the lab cluster"         kind version
probe kubectl required "the exam tool"                 kubectl version --client
probe helm    required "domain 2 (Helm)"               helm version --short
probe curl    required "Ingress checks"                curl --version
probe git     required "scripts locate the repo root" git --version

printf '\n%sOptional%s\n' "$B" "$N"
if probe yq optional "available on the exam hosts – worth practicing" yq --version; then
  yq_is_mikefarah || printf '              %sthis is not mikefarah/yq (the one used in the exam) – see learn/setup.md%s\n' "$Y" "$N"
fi
probe shellcheck optional "make lint (falls back to Docker)" shellcheck --version
probe kustomize  optional "kustomize edit fix (scenario S05); kubectl -k works without it" kustomize version
probe direnv     optional "auto-sets KUBECONFIG in this directory" direnv version
probe glow       optional "pretty task rendering in ckad start" glow --version
probe podman     optional "alternative to docker in exercise 1.01" podman --version

printf '\n%sLab cluster%s\n' "$B" "$N"
if kind get clusters 2>/dev/null | grep -qx ckad; then
  printf '  %s✔%s kind cluster "ckad" exists\n' "$G" "$N"
  if KUBECONFIG="$ROOT/.kube/ckad.kubeconfig" kubectl get nodes >/dev/null 2>&1; then
    printf '  %s✔%s reachable through the isolated kubeconfig (.kube/ckad.kubeconfig)\n' "$G" "$N"
  else
    printf '  %s–%s not reachable yet – run: make cluster-up (it regenerates .kube/ckad.kubeconfig)\n' "$Y" "$N"
  fi
else
  printf '  %s–%s kind cluster "ckad" not created yet – run: make cluster-up\n' "$Y" "$N"
fi

echo
if [ "$missing_required" -gt 0 ]; then
  printf '%s%d required tool(s) missing.%s Install instructions: learn/setup.md\n' "$R" "$missing_required" "$N"
  exit 1
fi
printf '%sAll required tools work.%s' "$G" "$N"
[ "$missing_optional" -gt 0 ] && printf ' %d optional tool(s) missing – see learn/setup.md' "$missing_optional"
echo
