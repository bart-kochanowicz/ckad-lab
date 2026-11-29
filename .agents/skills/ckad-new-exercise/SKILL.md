---
name: ckad-new-exercise
description: Author a new CKAD lab exercise or real-case scenario that follows this repository's conventions (meta.env, README, setup/verify/solution scripts) and passes the self-test. Use when the user wants a new exercise, scenario, or more practice on a specific topic.
disable-model-invocation: true
argument-hint: "Topic and domain, e.g. 'HPA, domain 3' or 'scenario: broken Helm release'"
---

Create a new task in the repository's format, then prove it works with the self-test.

## Where

- Exercise: `exercises/<D>-<domain-slug>/<D>.<NN>-<slug>/` – `<D>` is the domain 1–5, `<NN>` the next free number.
- Scenario (multi-domain, story-driven): `scenarios/S<NN>-<slug>/`.
- Namespace: `ex-<D>-<NN>` for exercises, `s<NN>-<slug>` for scenarios.

## Files

| File | Required | Content |
|---|---|---|
| `meta.env` | yes | `ID`, `TITLE`, `DOMAIN` (1–5 or `multi`), `NAMESPACES` (space separated), optional `CLUSTER_RESOURCES` (args for `kubectl delete`, e.g. `crd/x.y pv/z`), optional `HELM_RELEASES` (`ns/name`), `MINUTES` (target time), `WEIGHT` (exam weight %, 4–8 for exercises, 10 for scenarios) |
| `README.md` | yes | title, `**Domain:** … • **Namespace:** … • **Time:** …`, Context, Task (numbered, unambiguous names and values), Criteria, a `<details>` hint block, Documentation links (kubernetes.io / helm.sh only). Scenarios: Story + Tasks with points. |
| `setup.sh` | if needed | creates the starting state; always start with `ns_fresh <ns>`; copy starter files to `$(answers_dir <ID>)` |
| `verify.sh` | yes | a list of `check` calls followed by `summary` |
| `solution.sh` | yes | the reference solution, written the way you would do it in the exam (imperative where possible), with short comments explaining *why*; it must wait for readiness (`rollout status`, `kubectl wait`) |
| `cleanup.sh` | optional | removes things outside the namespaces (e.g. local docker images) |
| `files/` | optional | starter manifests/files used by `setup.sh` |

Every `.sh` file starts with:

```bash
#!/usr/bin/env bash
# <role>
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"
```

## verify.sh helpers (scripts/lib.sh)

`check [-p POINTS] "description" <predicate> [args]`, `section "title"`, `summary`.
Predicates: `jp NS RES JSONPATH`, `jp_eq`, `jp_match` (ERE), `exists`, `not_exists` (NS `-` = cluster-scoped),
`deploy_ready NS NAME [REPLICAS]`, `pod_ready`, `pods_ready NS SELECTOR [MIN]`, `live_pod NS SELECTOR`,
`can_i NS WHO VERB RESOURCE`, `cannot_i`, `file_has FILE ERE`, `file_eq FILE TEXT`,
`http_ok NS "labels" URL [ERE]` and `http_blocked NS "labels" URL` (from a temporary probe Pod that is compliant with PSA restricted
and has resource limits), `ingress_ok HOST PATH [ERE]` (through Traefik on localhost:8080).
Put complex conditions into a small shell function in `verify.sh` and pass its name to `check`.

## Rules

- Verify **behavior**, not just fields, whenever possible (real HTTP through Services/Ingress, NetworkPolicy blocks, `auth can-i`).
- Do not accept fragile signals: pick pods with `live_pod` (skips terminating Pods); never depend on timing without waiting.
- Use only images the lab preloads (`cluster/addons/preload-images.sh`); add new ones there.
- File answers go to `$CKAD_ANSWERS/<ID>/` (`answers/` is gitignored).
- Everything in English.

## Done means

```bash
./bin/ckad selftest <ID>
```

passes: right after setup the task must **not** be passing (the negative test), and after `solution.sh` it must
score full marks. Then run `make fmt` and `make check` (CI runs the same checks). Finally, add the exercise to the domain table
in `learn/0X-*.md` ("Exercises" section).
