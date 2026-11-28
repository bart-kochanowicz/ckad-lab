#!/usr/bin/env bash
# setup - prepares the cluster state for the task
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

ns_fresh ex-2-06
A="$(answers_dir 2.06)"
mkdir -p "$A/base" "$A/overlays/prod"
cp "$EX_DIR"/files/base/*.yaml "$A/base/"
