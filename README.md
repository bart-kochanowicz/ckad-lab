# CKAD Lab

A hands-on lab for the **Certified Kubernetes Application Developer (CKAD)** exam (Kubernetes v1.37):
theory, auto-graded exercises on a local kind cluster, real-case scenarios, a mock exam mode,
and AI-agent skills that coach you through it.

```
learn/        theory per exam domain + exam guide, cheat sheet, resources, AI workflow
exercises/    31 one-skill drills, grouped by exam domain (setup → you solve → auto-check)
scenarios/    6 real-case, multi-domain tests (greenfield, incident, release, audit, migration, batch)
bin/          ckad (the lab CLI) + kubectl/helm wrappers that always target the lab cluster
cluster/      kind config (1 control plane + 2 workers) and add-ons (metrics-server, Traefik)
scripts/      grading library, exam-like shell, vimrc
progress/     your results, mock exam reports, coach state (gitignored – private)
AGENTS.md     instructions for AI agents (CLAUDE.md imports it)
.agents/      CKAD skills (coach, quiz, hint, examiner, new-exercise) for Claude Code, Codex and OpenCode
```

## Requirements

Docker (or Podman), [kind](https://kind.sigs.k8s.io/), kubectl, helm, curl, git.
Optional: yq (mikefarah – installed on the exam hosts), shellcheck, kustomize, direnv, glow.
Install instructions (Homebrew, aqua, Linux): **[learn/setup.md](learn/setup.md)**. Check your machine with `make doctor`.

## Quick start

```bash
make doctor            # every required tool installed AND runnable
make up                # = make cluster-up: kind cluster "ckad" + metrics-server + Traefik (Ingress on http://localhost:8080)
make images            # optional: preload the images used by the tasks
make shell             # exam-like shell: alias k, $do, $now, completion, isolated KUBECONFIG

ckad list              # all tasks with status ✅ / 🟡 / ⬜
ckad start 1.01        # prepare the task in the cluster and print it
# ... solve it with kubectl ...
ckad check 1.01        # auto-grade, record the result and time in progress/history.csv
```

The bare `ckad` command is on the `PATH` inside `make shell` (or after `direnv allow`); anywhere else use `./bin/ckad`.
Other commands: `ckad task ID`, `ckad reset ID`, `ckad solution ID` (only after you tried!),
`ckad progress`, `ckad exam start|status|check|stop`, `ckad help`.

Something does not work (Docker not running, port 8080 taken, cluster gone after a restart, `ImagePullBackOff`, …)?
See **[Troubleshooting](learn/setup.md#6-troubleshooting)**.

> **Cluster isolation.** The lab never uses your `~/.kube/config`. `make cluster-up` writes the kind context only to
> `.kube/ckad.kubeconfig`; `bin/ckad`, `make shell` and the `bin/kubectl` / `bin/helm` wrappers always use that file,
> refuse to run if the context is not `kind-ckad`, and block `--context` / `--kubeconfig` / `config use-context`.
> So your other clusters are never touched – by you or by an AI agent. With direnv, `direnv allow` puts the wrappers
> first on the `PATH` for every shell in this directory.

## How to study

1. Read the exam guide: [learn/00-exam.md](learn/00-exam.md) and follow the 6-week plan in [learn/README.md](learn/README.md).
2. For each domain: read the notes (`learn/0X-*.md`), then do its exercises until each one is ✅ within its target time.
3. Do the scenarios `S01`–`S06` – they mix domains the way real work (and the exam) does.
4. Simulate the exam: `ckad exam start` picks ~15 random tasks weighted like the real exam
   (20/20/15/25/20%), gives you 120 minutes, and `ckad exam check` grades it against the 66% pass mark.
5. Finish with the two killer.sh sessions included with the exam registration.

### Exercises by domain

| Domain (weight) | Exercises |
|---|---|
| 1. Application Design and Build (20%) | `1.01` image build • `1.02` workload choice • `1.03` init containers • `1.04` native sidecar • `1.05` PV/PVC • `1.06` StatefulSet + ephemeral volumes |
| 2. Application Deployment (20%) | `2.01` rolling update/rollback • `2.02` blue/green • `2.03` canary • `2.04` Helm install/upgrade/rollback • `2.05` Helm inspect/template • `2.06` Kustomize overlays |
| 3. Observability and Maintenance (15%) | `3.01` API deprecations • `3.02` probes • `3.03` debugging probes • `3.04` top/logs/events • `3.05` debugging workloads |
| 4. Environment, Configuration and Security (25%) | `4.01` ConfigMap • `4.02` Secret • `4.03` requests/limits/quota • `4.04` ServiceAccount/RBAC • `4.05` SecurityContext • `4.06` CRD • `4.07` Pod Security Admission • `4.08` RBAC analysis • `4.09` ValidatingAdmissionPolicy |
| 5. Services and Networking (20%) | `5.01` Services • `5.02` Service troubleshooting • `5.03` Ingress • `5.04` NetworkPolicy • `5.05` NetworkPolicy troubleshooting |

### Real-case scenarios

| ID | Scenario |
|---|---|
| `S01` | New "payments" microservice on a locked-down platform (PSA restricted, quota, probes, Ingress, NetworkPolicy) |
| `S02` | Friday incident: the shop is down (several faults across Ingress, Service, probes, Secrets, quota) |
| `S03` | Release: canary → blue/green → bad hotfix → rollback |
| `S04` | Security audit: Secrets, least-privilege RBAC, SecurityContext, PSA |
| `S05` | Legacy repository migration: removed APIs, deprecated Kustomize fields, CRD version change |
| `S06` | Batch pipeline: CronJob with an init container, PVC, manual run, read-only viewer |

## Studying with an AI agent

Open the repo in **Claude Code, Codex or OpenCode** – all three read `AGENTS.md` and the skills in `.agents/skills/`
(details and per-tool syntax in [learn/ai-learning.md](learn/ai-learning.md); `make agents-check` validates the setup).
Claude Code syntax shown – use `$ckad-coach` in Codex and `@ckad-coach` in OpenCode:

- `/ckad-coach` – a multi-session tutor that tracks your mission, progress and weak spots,
- `/ckad-quiz` – spaced-repetition recall drills,
- `/ckad-hint <ID>` – graduated hints without spoilers,
- `/ckad-examiner` – a strict mock exam plus a written analysis,
- `/ckad-new-exercise <topic>` – generate more practice in the repo format.

## Every task is tested

Each task has `setup.sh` (starting state), `verify.sh` (behavioral checks: real HTTP through Services/Ingress,
NetworkPolicy blocks, `auth can-i`, …) and `solution.sh` (the reference solution).
`make selftest` runs, for every task: reset → setup → **verify must fail** → solution → **verify must pass**.

## Code checks (CI)

Every PR and every push to `main` runs [`.github/workflows/ci.yml`](.github/workflows/ci.yml) – no cluster needed:

| Check | Locally |
|---|---|
| shellcheck on every script | `make lint` |
| shfmt formatting (`-i 2 -ci`) | `make fmt-check` (fix with `make fmt`) |
| agent setup (AGENTS.md, `.agents/skills`, Codex/Claude adapters) | `make agents-check` |
| macOS `/bin/bash` 3.2 parsing + cluster-free `ckad` commands with BSD tools | `make syntax-check` |
| cluster-free `ckad` commands on Linux (bash 5, GNU tools) | `./bin/ckad list` |

`make check` runs all of them. The cluster-based `make selftest` is not part of CI – run it locally after changing tasks or `scripts/lib.sh`.

## Lab notes

- Ingress controller: **Traefik** (IngressClass `traefik`, default). ingress-nginx was retired by the Kubernetes
  project in 2026; the exam tests the Ingress *resource*, not a specific controller.
- NetworkPolicy is enforced by kindnet (kind ≥ 0.24), so policies actually block traffic.
- `make reset` (= `cluster-reset`) recreates the cluster from scratch, `make down` deletes it.
