#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-1-01
dir="$(answers_dir 1.01)/build"
mkdir -p "$dir"
cp "$EX_DIR/files/Dockerfile" "$EX_DIR/files/index.html" "$dir/"
