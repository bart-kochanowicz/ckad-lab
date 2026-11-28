#!/usr/bin/env bash
# agents-check – validates the provider-agnostic agent setup (Codex, OpenCode, Claude Code):
#   AGENTS.md is the source of truth, CLAUDE.md imports it, skills live in .agents/skills (Agent Skills format),
#   .claude/skills points there, and "explicit-only" is declared consistently for every tool.
# Compatible with bash 3.2 (macOS).
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT" || exit 1
G=$'\033[32m'
R=$'\033[31m'
N=$'\033[0m'
fails=0
ok() { printf '  %s✔%s %s\n' "$G" "$N" "$*"; }
bad() {
  printf '  %s✘%s %s\n' "$R" "$N" "$*"
  fails=$((fails + 1))
}

# frontmatter FILE KEY – value of a top-level key in the YAML frontmatter (between the first two '---' lines)
frontmatter() { awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 && index($0, k": ")==1 {sub(k": *", ""); print; exit}' "$1"; }

echo "Instructions"
[ -s AGENTS.md ] && ok "AGENTS.md exists (Codex, OpenCode, …)" || bad "AGENTS.md missing"
grep -qx '@AGENTS.md' CLAUDE.md 2>/dev/null && ok "CLAUDE.md imports @AGENTS.md (Claude Code)" || bad "CLAUDE.md must contain a line '@AGENTS.md'"

echo "Skills"
if [ -L .claude/skills ] && [ "$(cd .claude/skills 2>/dev/null && pwd -P)" = "$(cd .agents/skills && pwd -P)" ]; then
  ok ".claude/skills -> .agents/skills"
else
  bad ".claude/skills must be a symlink to ../.agents/skills"
fi
for dir in .agents/skills/*/; do
  dir="${dir%/}"
  id="$(basename "$dir")"
  f="$dir/SKILL.md"
  [ -s "$f" ] || {
    bad "$id: SKILL.md missing"
    continue
  }
  name="$(frontmatter "$f" name)"
  desc="$(frontmatter "$f" description)"
  dmi="$(frontmatter "$f" disable-model-invocation)"
  printf '%s' "$id" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' && [ ${#id} -le 64 ] || bad "$id: name must match ^[a-z0-9]+(-[a-z0-9]+)*$ and be ≤ 64 chars"
  [ "$name" = "$id" ] || bad "$id: frontmatter name '$name' must equal the directory name"
  [ -n "$desc" ] && [ ${#desc} -le 1024 ] || bad "$id: description missing or longer than 1024 chars"
  codex_explicit=no
  grep -Eq '^[[:space:]]*allow_implicit_invocation:[[:space:]]*false' "$dir/agents/openai.yaml" 2>/dev/null && codex_explicit=yes
  other_explicit=no
  [ "$dmi" = true ] && other_explicit=yes
  if [ "$codex_explicit" != "$other_explicit" ]; then
    bad "$id: explicit-only mismatch (SKILL.md disable-model-invocation=$other_explicit, agents/openai.yaml=$codex_explicit)"
  else
    ok "$id (explicit-only: $other_explicit)"
  fi
done

echo "Cluster guard"
[ -x bin/kubectl ] && ok "bin/kubectl wrapper is executable" || bad "bin/kubectl missing or not executable"
[ -L bin/helm ] && [ "$(readlink bin/helm)" = kubectl ] && ok "bin/helm -> kubectl" || bad "bin/helm must be a symlink to kubectl"
grep -q 'KUBECONFIG = ".kube/ckad.kubeconfig"' .codex/config.toml 2>/dev/null && ok ".codex/config.toml sets KUBECONFIG" || bad ".codex/config.toml must set KUBECONFIG"
grep -q '"KUBECONFIG": ".kube/ckad.kubeconfig"' .claude/settings.json 2>/dev/null && ok ".claude/settings.json sets KUBECONFIG" || bad ".claude/settings.json must set KUBECONFIG"

echo
[ "$fails" -eq 0 ] && {
  echo "${G}agents-check: OK${N}"
  exit 0
}
echo "${R}agents-check: $fails problem(s)${N}"
exit 1
