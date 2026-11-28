#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-3-01
A="$(answers_dir 3.01)"
mkdir -p "$A/manifests"
cp "$EX_DIR"/files/*.yaml "$A/manifests/"
