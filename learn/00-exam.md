# 00 – The CKAD exam: format, environment, strategy

> As of November 2026. Always double-check before your exam:
> [exam page](https://training.linuxfoundation.org/certification/certified-kubernetes-application-developer-ckad/),
> [curriculum (cncf/curriculum)](https://github.com/cncf/curriculum),
> [Important Instructions: CKA/CKAD](https://docs.linuxfoundation.org/tc-docs/certification/tips-cka-and-ckad).

## Format

| | |
|---|---|
| Delivery | online, proctored (PSI Secure Browser), **hands-on tasks in a terminal** – no multiple-choice questions |
| Duration | **2 hours** |
| Tasks | **15–20** (each with a weight in %, typically 2–10%) |
| Passing score | **66%** |
| K8s version | **v1.37** (the environment follows the newest minor release with a delay of about 4–8 weeks) |
| Included | 1 free retake + **2 killer.sh simulator sessions** (36 h of access each) |
| Validity | 2 years |

### Domain weights

| Domain | Weight | Notes | Exercises |
|---|---|---|---|
| Application Design and Build | 20% | [01](01-application-design-build.md) | `1.01`–`1.06` |
| Application Deployment | 20% | [02](02-application-deployment.md) | `2.01`–`2.06` |
| Application Observability and Maintenance | 15% | [03](03-observability-maintenance.md) | `3.01`–`3.05` |
| Application Environment, Configuration and Security | **25%** | [04](04-environment-config-security.md) | `4.01`–`4.09` |
| Services and Networking | 20% | [05](05-services-networking.md) | `5.01`–`5.05` |

## Allowed documentation (in the browser inside the exam environment)

- https://kubernetes.io/docs (search is fine, but do not open results outside the allowed domains)
- https://kubernetes.io/blog
- https://helm.sh/docs

Gateway API is **not** in scope for CKAD (it is in CKA). Kustomize is in scope, and its documentation lives
on kubernetes.io ("Declarative Management of Kubernetes Objects Using Kustomize").

## The environment – what you need to know

- You work on a remote Linux desktop. Every task names a **context / host**. At the start of each task, run the
  given command (`kubectl config use-context ...` or `ssh <host>`). **Wrong place = 0 points.**
- On the task hosts: `kubectl` with the `k` alias and autocompletion, `yq`, `curl`, `wget`, `man`, `helm`.
  Nested `ssh` does not work – `exit` back to the base host.
- Copy/paste in the terminal: **Ctrl+Shift+C / Ctrl+Shift+V**. Closing a browser tab: Ctrl+Alt+W (not Ctrl+W!).
- The Insert key is disabled – use `i` in vim.
- File answers (e.g. "write the result to `/opt/course/3/out.txt`") – write them **exactly** to the given path.

## The first 60 seconds of the exam

```bash
export do="--dry-run=client -o yaml"      # k run x --image=nginx $do > x.yaml
export now="--force --grace-period 0"     # k delete pod x $now
cat >> ~/.vimrc <<'EOF'
set expandtab tabstop=2 shiftwidth=2 autoindent number
EOF
```

The equivalent in this repository: `make shell` (or `source scripts/exam-shell.sh`).

## Time strategy

1. **First pass** (≈80 min): work through the tasks in order, but **skip** anything that will take more than 6–7 min.
   Note the numbers of skipped tasks (the exam environment has a notepad).
2. **Second pass** (≈30 min): the skipped tasks, highest weight first.
3. **Last 10 min**: verification – are the resources in the **right namespace**, and do they work (`k get ... -n X`)?

Habits that save points:
- **Imperative first, then edit**: `k create ... $do > f.yaml` → `vim f.yaml` → `k apply -f f.yaml`.
- `k explain pod.spec.containers.securityContext --recursive | less` instead of searching the docs.
- Always **verify the result** (`k get`, `k describe`, `curl`) – a partial solution usually earns partial points.
- Changing immutable Pod fields: `k replace --force -f pod.yaml` (deletes and recreates).
- Do not fight a single task for 15 minutes. 66% is about 2/3 of the tasks.

## Preparation – when are you ready?

- [ ] every exercise in `ckad list` is ✅, each within its target time,
- [ ] every scenario `S01`–`S06` is ✅,
- [ ] 2× `ckad exam start` with a score ≥ 80% (a buffer for stress and an unfamiliar environment),
- [ ] both killer.sh sessions (they are harder than the exam – ≥ 60% is a good sign),
- [ ] PSI technical requirements checked (camera, microphone, a single monitor, an empty room/desk).
