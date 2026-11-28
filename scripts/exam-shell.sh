# shellcheck shell=bash
# Load in a terminal:  source scripts/exam-shell.sh   (bash or zsh)
# Recreates an exam-like environment and isolates kubectl from your other clusters.

# bash: BASH_SOURCE; zsh: $0 is the path of the sourced file (portable syntax, so shellcheck/shfmt can parse it)
_here="${BASH_SOURCE[0]:-$0}"
CKAD_ROOT="$(cd "$(dirname "$_here")/.." && pwd)"
. "$CKAD_ROOT/scripts/env.sh"
ckad_ensure_kubeconfig || return 1
export PATH="$CKAD_ROOT/bin:$PATH"

# --- same as in the exam ---
alias k=kubectl
# --- worth typing yourself at the start of the exam (takes 20 seconds) ---
export do="--dry-run=client -o yaml"                                                   # k run nginx --image=nginx $do > pod.yaml
export now="--force --grace-period 0"                                                  # k delete pod x $now
kn() { kubectl config set-context --current --namespace "${1:?usage: kn NAMESPACE}"; } # kn my-namespace

if [ -n "${ZSH_VERSION:-}" ]; then
  autoload -Uz compinit && compinit -C
  # zsh only (bash 3.2 cannot source a process substitution – see the eval in the bash branch)
  # shellcheck disable=SC1090
  source <(kubectl completion zsh)
  compdef k=kubectl 2>/dev/null
else
  eval "$(kubectl completion bash)" # bash 3.2 (macOS) cannot `source <(...)`
  complete -o default -F __start_kubectl k
fi

export PS1="(ckad) ${PS1:-\$ }"
echo "✅ CKAD environment: KUBECONFIG=$KUBECONFIG, context=$(kubectl config current-context)"
echo "   alias k, variables \$do and \$now. Tip: cp $CKAD_ROOT/scripts/vimrc ~/.vimrc"
unset _here
