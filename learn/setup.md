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
make cluster-up      # kind cluster + metrics-server + Traefik
make images          # optional: preload images
make shell           # exam-like shell
ckad list
```

Optional with direnv: `direnv allow` once – every shell in this directory then targets the lab cluster.
