#!/usr/bin/env bash
# verify - automated grading (ckad check)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-4-06
section "4.06 CRD"
check "crd.txt = backups.stable.ckad.io" file_eq "$CKAD_ANSWERS/4.06/crd.txt" backups.stable.ckad.io
check "Backup daily: schedule '0 2 * * *', target data-pvc, retentionDays 7" jp_eq $N backups.stable.ckad.io/daily '{.spec.schedule}|{.spec.target}|{.spec.retentionDays}' '0 2 * * *|data-pvc|7'
check "Backup invalid does not exist (rejected by validation)" not_exists $N backups.stable.ckad.io/invalid
check "CRD websites.web.ckad.io is Established" jp_eq - crd/websites.web.ckad.io '{.status.conditions[?(@.type=="Established")].status}' True
check "CRD Website: Namespaced, kind Website" jp_eq - crd/websites.web.ckad.io '{.spec.scope}/{.spec.names.kind}' 'Namespaced/Website'
check "CRD Website: spec.domain is required" jp_match - crd/websites.web.ckad.io '{.spec.versions[0].schema.openAPIV3Schema.properties.spec.required}' 'domain'
check "Website blog: domain blog.ckad.local" jp_eq $N websites.web.ckad.io/blog '{.spec.domain}' blog.ckad.local
summary
