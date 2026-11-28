#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

N=ex-2-05
A="$CKAD_ANSWERS/2.05"
helm repo add podinfo https://stefanprodan.github.io/podinfo
helm repo update podinfo
helm list -n $N                                  # CHART: podinfo-6.7.0
helm list -n $N -f '^frontend$' -o json | sed 's/.*"chart":"podinfo-\([^"]*\)".*/\1/' > "$A/chart-version.txt"
cat "$A/chart-version.txt"

cat > "$A/values.yaml" <<'EOF'
replicaCount: 2
resources:
  limits:
    memory: 128Mi
EOF
helm upgrade frontend podinfo/podinfo --version 6.7.1 -n $N -f "$A/values.yaml" --wait
helm uninstall legacy -n $N
helm template frontend podinfo/podinfo --version 6.7.1 --set replicaCount=5 > "$A/rendered.yaml"
