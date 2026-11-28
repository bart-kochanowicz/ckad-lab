# CKAD lab – the most common commands. Details: README.md
SHELL := /bin/bash
CKAD  := ./bin/ckad

.PHONY: help doctor agents-check cluster-up cluster-down cluster-reset up down reset addons images status shell list progress exam selftest lint

help: ## Show the available commands
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN{FS=":.*?## "}{printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

doctor: ## Check that every required tool is installed and actually runs (see learn/setup.md)
	@./scripts/doctor.sh

agents-check: ## Validate the agent setup for Codex / OpenCode / Claude Code (AGENTS.md, .agents/skills)
	@./scripts/check-agents.sh

cluster-up: ## Create the kind cluster 'ckad' (1 CP + 2 workers) + add-ons
	@mkdir -p .kube
	@# --kubeconfig: kind must never touch ~/.kube/config (it would switch your current context)
	@kind get clusters 2>/dev/null | grep -qx ckad || kind create cluster --config cluster/kind-config.yaml --kubeconfig .kube/ckad.kubeconfig
	@./cluster/addons/install.sh

cluster-down: ## Delete the kind cluster 'ckad'
	kind delete cluster --name ckad --kubeconfig .kube/ckad.kubeconfig
	@rm -f .kube/ckad.kubeconfig

cluster-reset: cluster-down cluster-up ## Recreate the cluster from scratch

# Short aliases
up: cluster-up ## Alias for cluster-up
down: cluster-down ## Alias for cluster-down
reset: cluster-reset ## Alias for cluster-reset

addons: ## (Re)install the add-ons: metrics-server, Traefik
	@./cluster/addons/install.sh

images: ## Load the task images onto the kind nodes
	@./cluster/addons/preload-images.sh

status: ## Lab cluster status
	@$(CKAD) status

shell: ## Exam-like shell (alias k, $$do, isolated KUBECONFIG)
	@bash --rcfile <(echo '[ -f ~/.bashrc ] && . ~/.bashrc; . scripts/exam-shell.sh') -i

list: ## List exercises and scenarios with their status
	@$(CKAD) list

progress: ## Progress per exam domain
	@$(CKAD) progress

exam: ## Mock exam (random tasks weighted by domain, 120 min)
	@$(CKAD) exam start

selftest: ## Check that every reference solution passes and no task passes trivially (slow)
	@$(CKAD) selftest

SCRIPTS = bin/ckad bin/kubectl scripts/env.sh scripts/lib.sh scripts/doctor.sh scripts/check-agents.sh cluster/addons/*.sh $$(find exercises scenarios -name '*.sh')

lint: ## shellcheck every script (falls back to the shellcheck Docker image)
	@if shellcheck --version >/dev/null 2>&1; then shellcheck -x -S warning $(SCRIPTS); \
	else docker run --rm -v "$$PWD:/mnt" -w /mnt koalaman/shellcheck:v0.10.0 -x -S warning $(SCRIPTS); fi && echo "shellcheck: OK"
