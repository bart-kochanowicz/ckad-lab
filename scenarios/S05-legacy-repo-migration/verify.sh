#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=s05-migrate
R="$CKAD_ANSWERS/S05/repo"
no_beta() { ! grep -rEq 'apiVersion: *[a-z./]*v[0-9]+(alpha|beta)[0-9]*$' "$R" --include='*.yaml' --exclude=kustomization.yaml; }
no_old_kustomize() { ! grep -rEq '^(bases|patchesStrategicMerge|commonLabels):' "$R"; }
renders() { kubectl kustomize "$R/overlays/prod" >/dev/null 2>&1; }
section "S05 APIs"
check -p 2 "no alpha/beta versions in the manifests" no_beta
check "the overlay renders without errors" renders
check "CronJob inventory-sync (batch/v1) exists" exists $N cronjob.v1.batch/inventory-sync
check "Ingress inventory: ingressClassName traefik" jp_eq $N ingress/inventory '{.spec.ingressClassName}' traefik
check -p 2 "Archive weekly (v1): source inventory-db, retention 30" jp_eq $N archives.v1.storage.ckad.io/weekly '{.spec.source}/{.spec.retention}' 'inventory-db/30'
section "S05 Kustomize"
check -p 2 "no bases / patchesStrategicMerge / commonLabels" no_old_kustomize
check "label part-of=inventory in the Deployment selector" jp_eq $N deploy/inventory '{.spec.selector.matchLabels.app\.kubernetes\.io/part-of}' inventory
section "S05 Deployment"
check -p 3 "Deployment inventory: 2 ready replicas" deploy_ready $N inventory 2
check -p 2 "inventory.ckad.local → inventory-ok" ingress_ok inventory.ckad.local / inventory-ok
check -p 2 "cronjob-removed.txt = 1.25" file_eq "$CKAD_ANSWERS/S05/cronjob-removed.txt" 1.25
summary
