# Learning with an AI agent

This repository ships **CKAD-specific skills** that work in **Claude Code, Codex and OpenCode** (and any other agent
that supports the open [Agent Skills](https://agentskills.io) format). They turn the agent into a coach, a quiz master,
a hint-giver and an exam proctor – while **you** keep doing the hands-on work, which is the only thing that prepares you
for a performance-based exam.

The design is adapted from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT): `teach`
(stateful, mission-driven teaching with learning records, retrieval practice, spacing and interleaving),
`grilling` (a relentless one-question-at-a-time interview) and `scaffold-exercises` (problem/solution exercise structure).

## The skills

| Skill | What it does |
|---|---|
| `ckad-coach [topic]` | Multi-session tutor. Interviews you once (mission, exam date, experience), then each session: retrieval warm-up → short lesson grounded in `learn/` and kubernetes.io → an exercise in the lab → debrief → a learning record. Picks the next topic from your progress and the domain weights. |
| `ckad-quiz [domain]` | Spaced-repetition flashcards (Leitner boxes) in `progress/coach/flashcards.md`. Free-recall questions that mirror the exam: "type the command that…". |
| `ckad-hint <ID>` | Graduated, Socratic hints for the task you are working on (the agent may also pick it up when you say you are stuck). Inspects the lab cluster read-only and never reveals the solution unless you ask. |
| `ckad-examiner [tasks minutes]` | Strict mock exam: `ckad exam start`, no hints, then grading and a written analysis with a 7-day plan. |
| `ckad-new-exercise <topic>` | Writes a new exercise/scenario in the repo format and proves it with `ckad selftest`. |

## Using them in your agent

| | Claude Code | Codex | OpenCode |
|---|---|---|---|
| Instructions | `CLAUDE.md` → imports `AGENTS.md` | `AGENTS.md` | `AGENTS.md` |
| Skills read from | `.claude/skills` (symlink → `.agents/skills`) | `.agents/skills` | `.agents/skills` (also `.claude/skills`; same files) |
| Invoke a skill | `/ckad-coach` | `$ckad-coach` or `/skills` | `@ckad-coach`, or ask "use the ckad-coach skill" |
| Explicit-only skills | `disable-model-invocation: true` | `agents/openai.yaml` (`allow_implicit_invocation: false`) | `disable-model-invocation: true` |
| Lab-cluster isolation | `bin/kubectl`, `bin/helm` wrappers + `.claude/settings.json` (`KUBECONFIG`) | wrappers + `.codex/config.toml` (`shell_environment_policy`, needs a *trusted* project) | wrappers (OpenCode has no per-project env setting) |

The examples below use the Claude Code syntax (`/ckad-coach`); in Codex type `$ckad-coach`, in OpenCode `@ckad-coach`.
Edit skills only in `.agents/skills/`, then run `make agents-check`.

## Suggested weekly rhythm

| Day | Activity |
|---|---|
| Mon–Thu | `/ckad-coach` (one topic + one exercise per day) |
| Fri | `/ckad-quiz` + redo every 🟡 exercise from `ckad list` |
| Sat | one real-case scenario `S0x` against the clock |
| Sun | rest, or a short `/ckad-examiner 8 60` from week 4 on |

## Learner state (all in `progress/`, private)

`progress/` is gitignored – never commit or push it. In a git worktree, `./bin/ckad` links it to the main checkout's
`progress/`, so every session sees the same state (see `progress/README.md`).

```
progress/
├── history.csv              # every ckad check result (written by bin/ckad)
├── exams/                   # mock exam reports (+ the examiner's analysis)
└── coach/
    ├── MISSION.md           # why/when you are taking CKAD – grounds all teaching
    ├── NOTES.md             # your preferences
    ├── flashcards.md        # the quiz deck
    └── learning-records/    # 0001-<slug>.md … insights and recurring mistakes
```

## Optional: the original mattpocock/skills

The general-purpose originals work well next to the CKAD skills (for example `grill-me` to stress-test your
understanding of a design such as "how would I expose this app securely?"). Check the
[repository README](https://github.com/mattpocock/skills) for the current install commands; at the time of writing:

```bash
claude plugin install mattpocock-skills@claude-plugins-official          # Claude Code
codex plugin marketplace add mattpocock/skills && codex plugin add mattpocock-skills@mattpocock   # Codex
npx skills@latest add mattpocock/skills -a opencode                      # OpenCode (or any other agent via -a)
```

## Ground rules for the agent (in `AGENTS.md`)

- It only ever talks to the lab cluster, through `bin/kubectl` / `bin/helm` (isolated kubeconfig `.kube/ckad.kubeconfig`,
  context `kind-ckad`; switching or overriding the context is blocked).
- It does not solve exercises for you unless you explicitly ask for the solution.
- Version-specific facts come from the official docs, not from its memory.
