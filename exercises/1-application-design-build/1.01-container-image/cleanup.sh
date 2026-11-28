#!/usr/bin/env bash
# cleanup - removes anything outside the task namespaces (ckad reset)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

docker rmi ckad/hello:1.0 >/dev/null 2>&1 || podman rmi ckad/hello:1.0 >/dev/null 2>&1 || true
