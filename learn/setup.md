# Workstation setup

Everything the lab needs on your machine, how to install it, and how to check that it works.

## 1. Check what you have

```bash
make doctor
```

It runs every tool (`<tool> --version`) instead of only looking it up on the `PATH`, so a broken install is reported as ✘.
Required tools must all be ✔; optional ones are nice to have.

| Tool | Required | Used for |
|---|---|---|
| Docker (or Podman) | yes | container runtime for kind; building images in exercise 1.01 |
| kind | yes | the lab cluster |
| kubectl | yes | everything – it is the exam tool |
| helm | yes | domain 2 (exercises 2.04, 2.05) |
| curl, git | yes | Ingress checks; scripts locate the repo root |
| **yq** (mikefarah) | optional | installed on the exam hosts – practice quick YAML edits with it |
| shellcheck | optional | `make lint` (falls back to the `koalaman/shellcheck` Docker image) |
| kustomize | optional | `kustomize edit fix` in scenario S05 (`kubectl apply -k` works without it) |
| direnv | optional | sets `KUBECONFIG` automatically in this directory |
| glow | optional | renders task READMEs nicely in `ckad start` |

## 2. Install – Homebrew (macOS)

```bash
brew install kind kubectl helm yq shellcheck kustomize direnv glow
brew install --cask docker        # or Docker Desktop / OrbStack / Colima – any Docker-compatible runtime
```

## 3. Install – aqua

If you manage CLI tools with [aqua](https://aquaproj.github.io/), add the packages to an aqua config and install them.
`aqua g -i` writes into the config file aqua finds (an `aqua.yaml` in the current or a parent directory, or the
global config from `$AQUA_GLOBAL_CONFIG`). If it reports `configuration file isn't found`, create a global one first:

```bash
# one-time: a global aqua config (add the export to ~/.zshrc)
mkdir -p ~/.config/aquaproj-aqua
export AQUA_GLOBAL_CONFIG="$HOME/.config/aquaproj-aqua/aqua.yaml"
(cd ~/.config/aquaproj-aqua && aqua init)

# add the packages and install them
aqua g -i -o "$AQUA_GLOBAL_CONFIG" kubernetes-sigs/kind kubernetes/kubernetes/kubectl helm/helm \
  mikefarah/yq koalaman/shellcheck kubernetes-sigs/kustomize direnv/direnv charmbracelet/glow
aqua i -a
make doctor
```

> **Pitfall: aqua shims.** aqua puts a shim for every package it has ever known on the `PATH`.
> If the package is missing from your *current* aqua config, `which yq` still succeeds, but running it fails with
> `aqua failed ... error="command is not found"`. Fix: add the package with `aqua g -i <package>` (or to your global config)
> and run `aqua i`. `make doctor` detects this case and says so.

## 4. Linux (Debian/Ubuntu)

```bash
sudo apt-get install -y docker.io curl git shellcheck direnv
# kubectl, kind, helm, yq, kustomize: download the binaries from their release pages, e.g.
#   https://kubernetes.io/docs/tasks/tools/       https://kind.sigs.k8s.io/docs/user/quick-start/#installation
#   https://helm.sh/docs/intro/install/           https://github.com/mikefarah/yq/releases
```

Note: `apt install yq` on some distributions installs a *different* Python-based `yq`. The exam uses mikefarah/yq;
`make doctor` warns when it finds the other one.

## 5. Start the lab

```bash
make doctor          # all required ✔
make up              # kind cluster + metrics-server + Traefik (= make cluster-up)
make images          # optional: preload images
make shell           # exam-like shell
ckad list
```

**Where does `ckad` work?** The bare `ckad` command (and the lab-safe `kubectl`/`helm` wrappers) is on the `PATH`
only inside `make shell`, or in every shell in this directory after `direnv allow`. Anywhere else, call it as
`./bin/ckad` (e.g. `./bin/ckad list`).

## 6. Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `make doctor` shows ✘ for a tool that `which` finds | the line under ✘ shows the real error; if it says the tool is a version-manager shim, the package is missing (aqua) | for a shim: see the aqua pitfall in section 3; otherwise fix what the error says (e.g. start Docker) |
| `Cannot connect to the Docker daemon` / kind fails immediately | Docker (Desktop, OrbStack, Colima) is not running | start it, then `make up` |
| kind with Podman instead of Docker | kind uses Docker by default | `export KIND_EXPERIMENTAL_PROVIDER=podman`, then `make up` |
| `make up` fails with a port 8080/8443 "already allocated" / "address already in use" error | another process uses the Ingress ports | find it: `lsof -iTCP:8080 -sTCP:LISTEN`, stop it, run `make up` again. The lab expects 8080: Ingress checks in `scripts/lib.sh` (`ingress_ok`) use `localhost:8080`, so changing `hostPort` in `cluster/kind-config.yaml` also requires changing it there |
| after a Docker or laptop restart nothing responds (`connection refused`, `ckad status` hangs) | the kind node containers have restart policy `on-failure`, so they stay stopped after a clean shutdown | `docker start ckad-control-plane ckad-worker ckad-worker2`, wait ~30 s; if it is still broken: `make reset` |
| `❌ kind cluster 'ckad' not found` | the cluster was deleted (or never created) | `make up` |
| `❌ Safety guard: … context …, expected 'kind-ckad'` | `.kube/ckad.kubeconfig` is stale (cluster recreated) or its context was edited | `make up` regenerates it when the API endpoint or the current context differ (the cluster is reused if it exists); if it still fails: `rm .kube/ckad.kubeconfig && make up` |
| Pods stuck in `ImagePullBackOff` for `nginx`/`busybox`/… images | Docker Hub rate limit or slow network | `make images` (pulls once on your machine and loads the images into the nodes), or `docker login` |
| `curl -H "Host: …" localhost:8080` returns **404** | Traefik is running, but no Ingress rule matches: wrong host/path, missing or wrong `ingressClassName` (must be `traefik`), or the backend Service does not exist | `./bin/kubectl describe ingress NAME` – check host, path, class and backend |
| `curl … localhost:8080` → **connection refused / reset** or a timeout | Traefik itself is down (or the cluster is stopped, see above) | `./bin/kubectl -n traefik get pods`; `make addons` reinstalls it |
| `kubectl top` → `metrics not available yet` | metrics-server needs ~1 min after Pods start | wait; if it persists: `./bin/kubectl -n kube-system get pods -l app.kubernetes.io/name=metrics-server`, `make addons` |
| a task is in a weird state / you want to start over | leftovers from a previous attempt | `ckad reset ID`, then `ckad start ID` |
| `ckad exam start` says an exam is already running | an earlier mock exam was not graded | `ckad exam check` grades it (after that a new `ckad exam start` cleans it up automatically), or `ckad exam stop` discards it |
| `ckad check` fails although you are sure it works | you may be in the wrong namespace, or a resource name differs | read the ✘ lines – each one names the exact resource/field; compare with the task's "Criteria" |
| everything is broken | – | `make reset` recreates the cluster from scratch (your `progress/` is kept) |
