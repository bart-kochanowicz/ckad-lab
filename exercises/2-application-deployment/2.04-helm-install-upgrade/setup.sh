#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

helm uninstall web -n ex-2-04 >/dev/null 2>&1
ns_fresh ex-2-04
