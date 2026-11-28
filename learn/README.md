# Learn

Theory, split by CKAD exam domain. Every file follows the same structure:
**concepts → key YAML → quick commands → exam pitfalls → self-check → exercises → documentation**.

| File | Content |
|---|---|
| [setup.md](setup.md) | installing the tools (Homebrew, aqua, Linux), checking them with `make doctor`, troubleshooting |
| [00-exam.md](00-exam.md) | exam format, the PSI environment, allowed documentation, time strategy |
| [01-application-design-build.md](01-application-design-build.md) | images, workloads, multi-container patterns, volumes |
| [02-application-deployment.md](02-application-deployment.md) | rolling update, blue/green, canary, Helm, Kustomize |
| [03-observability-maintenance.md](03-observability-maintenance.md) | deprecations, probes, monitoring, logs, debugging |
| [04-environment-config-security.md](04-environment-config-security.md) | CRDs, authn/authz/admission, resources, ConfigMap, Secret, SA, SecurityContext |
| [05-services-networking.md](05-services-networking.md) | Service, Ingress, NetworkPolicy |
| [kubectl-cheatsheet.md](kubectl-cheatsheet.md) | the most important imperative commands, jsonpath, explain |
| [resources.md](resources.md) | external material, simulators, community |
| [ai-learning.md](ai-learning.md) | how to study with an AI agent – Claude Code, Codex, OpenCode (skills in `.agents/skills/`) |

## Study plan (6 weeks, ~1 h a day)

Rule: **short theory, long practice**. Every day: 10–15 min of reading, the rest in the terminal.
Spread your reviews over time (spacing) and mix topics (interleaving) – that builds long-term memory,
not just in-the-moment fluency.

| Week | Topic | To do |
|---|---|---|
| 0 | Environment | [setup.md](setup.md), `make doctor`, `make cluster-up`, `make shell`, read [00](00-exam.md) and the [cheatsheet](kubectl-cheatsheet.md). Practice vim (YAML: indentation, copying blocks). |
| 1 | Design & Build | [01](01-application-design-build.md) + exercises `1.01`–`1.06` |
| 2 | Environment, Config & Security (part 1) | [04](04-environment-config-security.md) (ConfigMap, Secret, resources, SA/RBAC) + `4.01`–`4.04`, `4.08`; review: 2 random exercises from week 1 |
| 3 | Environment, Config & Security (part 2) + Observability | `4.05`–`4.07`, `4.09`; [03](03-observability-maintenance.md) + `3.01`–`3.05` |
| 4 | Deployment + Networking | [02](02-application-deployment.md) + `2.01`–`2.06`; [05](05-services-networking.md) + `5.01`–`5.05` |
| 5 | Real-case scenarios | `S01`–`S06` (each against the clock), redo the exercises marked 🟡 in `ckad list` |
| 6 | Simulation | 2× `ckad exam start`, killer.sh session 1 → analyze mistakes → killer.sh session 2 → the exam |

After every exercise: `ckad check ID`. If the score is < 100% or you went over the target time, come back to it in 2–3 days.
