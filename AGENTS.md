# CKAD lab – instructions for AI agents

This file is the single source of truth for every coding agent (Codex, OpenCode, Claude Code, …).
`CLAUDE.md` only imports it.

This repository is a self-study lab for the CKAD exam: `learn/` (theory), `exercises/` (one-skill drills, by exam domain),
`scenarios/` (multi-domain real-case tests), `bin/ckad` (the lab CLI) and `scripts/lib.sh` (the grading library).
Everything in the repository is written in English.

## Cluster safety – the most important rule

The machine this repo runs on has **other kubeconfig contexts, including production clusters**, and the default
kubeconfig may point at one of them.

- Only ever operate on the lab cluster: kind cluster `ckad`, context `kind-ckad`.
- **Never run the bare `kubectl` or `helm`.** Use the lab wrappers `./bin/kubectl` and `./bin/helm`: they force
  `KUBECONFIG=.kube/ckad.kubeconfig`, verify the context is `kind-ckad`, and block `--context`, `--kubeconfig`,
  `--kube-context` and `kubectl config use-context`. Prefer `./bin/ckad …` for task operations.
- Never pass another kubeconfig or context, and never edit `~/.kube/config`.
- `kind create/delete cluster` must always get `--kubeconfig .kube/ckad.kubeconfig` (use `make cluster-up` / `make cluster-down`),
  otherwise kind rewrites `~/.kube/config` and switches the user's current context.
- If `.kube/ckad.kubeconfig` is missing, run `make cluster-up`; never fall back to the default kubeconfig.

## The learner comes first

- Do not solve exercises or scenarios for the learner unless they explicitly ask for the solution.
  Use the `ckad-hint` skill's graduated hints instead.
- During a mock exam (`.exam/current/ids` exists and `.exam/current/graded` does not) give no hints at all.
- Ground version-specific facts in kubernetes.io/docs or helm.sh/docs (the only docs allowed in the exam), not in memory.

## Skills

Reusable workflows live in `.agents/skills/<name>/SKILL.md` (Agent Skills format: YAML frontmatter with `name` and
`description`, then Markdown instructions). Codex and OpenCode read `.agents/skills/` directly; `.claude/skills` is a
symlink to it for Claude Code. Edit skills only in `.agents/skills/`.

| Skill | Purpose | Explicit-only |
|---|---|---|
| `ckad-coach` | multi-session tutor (mission, lessons, learning records) | yes |
| `ckad-quiz` | spaced-repetition recall drills | yes |
| `ckad-hint` | graduated hints for the current task (may be picked automatically) | no |
| `ckad-examiner` | strict mock exam + analysis | yes |
| `ckad-new-exercise` | author a new task in the repo format | yes |

"Explicit-only" is expressed per tool: `disable-model-invocation: true` in SKILL.md (Claude Code, OpenCode) and
`agents/openai.yaml` → `policy.allow_implicit_invocation: false` (Codex). Keep both in sync; `make agents-check` verifies it.

## Conventions

- Task format and helpers: see `.agents/skills/ckad-new-exercise/SKILL.md`.
- Any new or changed task must pass `./bin/ckad selftest <ID>` (negative test right after setup + full marks after the solution).
- Scripts must stay compatible with macOS bash 3.2 and BSD tools (no `mapfile`, associative arrays, `source <(...)`,
  `sed -i` without a suffix, GNU-only flags). Run `make check` before finishing (shellcheck, shfmt, agents-check, `/bin/bash -n`) – CI runs the same checks on every PR.
- Format scripts with `make fmt` (shfmt `-i 2 -ci`); CI fails on unformatted scripts.
- File answers go to `answers/<ID>/` (gitignored). Learner state lives in `progress/` (gitignored – **never commit
  or push it**, the repository is public). In a git worktree, `progress/` is shared with the main checkout through
  symlinks that any `./bin/ckad` command creates, so run `./bin/ckad progress` before reading learner state.
