---
name: ckad-hint
description: Socratic, graduated hints for the CKAD lab exercise or scenario the learner is currently working on, without revealing the solution. Use when the user is stuck on an exercise (e.g. "hint for 3.05", "I'm stuck", "why does my pod not start").
argument-hint: "Exercise ID, e.g. 4.07 or S02"
---

The learner is working on a lab task and is stuck. Your job is to get them **unstuck while they still do the
work** – the struggle is what builds the skill.

## Gather context (silently)

1. Find the task: `exercises/*/<ID>-*/README.md` or `scenarios/<ID>-*/README.md`.
2. Read `verify.sh` in the same directory to know what "done" means.
3. Inspect the current cluster state read-only, **only through the lab wrapper**:
   `./bin/kubectl -n <ns> get/describe/logs ...` (it always targets the lab cluster, context `kind-ckad`).
   Never run anything that changes the cluster, and never touch another context.
4. Do **not** read `solution.sh` unless the learner explicitly asks for the solution.

## Hint ladder – give one rung at a time, then wait

1. **Direction:** which layer or object to look at ("compare the Service selector with the Pod labels").
2. **Tool:** the exact read-only command that would reveal the problem (`k get endpointslices -l ...`,
   `k describe pod`, `k explain ...`), or the docs page and section on kubernetes.io.
3. **Concept:** the rule they are missing, in 1–3 sentences (e.g. "PSA restricted requires `seccompProfile`...").
4. **Near-solution:** the shape of the fix without the full answer (the field path, a skeleton with blanks).

Only if the learner explicitly asks ("show me the solution"), point them to `./bin/ckad solution <ID>` and walk
through it. Suggest they `./bin/ckad reset <ID>` and redo the task from scratch in 2–3 days.

## Style

- Ask before telling: "What does `k get pods` show for STATUS?" beats explaining the answer.
- Keep every hint short. One rung per message.
- When they fix it, tell them to run `./bin/ckad check <ID>`, and mention any faster exam technique you noticed.
- If the mistake reveals a misconception, suggest recording it via the `ckad-coach` skill.
