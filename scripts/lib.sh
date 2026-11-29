# shellcheck shell=bash
# Helper library for setup.sh / verify.sh / solution.sh.
# Loading (the first line of a task script):
#   . "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"
#
# Compatible with bash 3.2 (the macOS default).

set -u
if [ -z "${CKAD_ROOT:-}" ]; then
  CKAD_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi
# shellcheck source=scripts/env.sh
. "$CKAD_ROOT/scripts/env.sh"
ckad_ensure_kubeconfig >/dev/null || exit 2
ckad_guard_context || exit 2

# The directory of the task that called the script (e.g. for files in files/).
EX_DIR="$(cd "$(dirname "$0")" && pwd)"
export EX_DIR
PROBE_IMAGE="busybox:1.36"

# ---------------------------------------------------------------- setup ----

# ns_fresh NS... – deletes (if it exists) and creates a clean namespace with the lab label
ns_fresh() {
  local ns
  for ns in "$@"; do
    kubectl delete namespace "$ns" --ignore-not-found --wait=true --timeout=180s >/dev/null 2>&1
    kubectl create namespace "$ns" >/dev/null
    kubectl label namespace "$ns" ckad-lab=true --overwrite >/dev/null
  done
}

# wait_deploy NS NAME [timeout] – waits for the rollout to finish (does not abort the script on error)
wait_deploy() {
  kubectl -n "$1" rollout status "deployment/$2" --timeout="${3:-120s}" >/dev/null 2>&1 || true
}

# answers_dir ID – creates and prints the directory for file answers (answers/<ID>)
answers_dir() {
  mkdir -p "$CKAD_ANSWERS/$1"
  printf '%s\n' "$CKAD_ANSWERS/$1"
}

# ---------------------------------------------------------------- verify ---

_PTS=0
_MAX=0
_FAILED=0

# check [-p POINTS] "description" command [args...]
# The command (a function or a program) must return 0 when the condition holds.
check() {
  local pts=1
  if [ "$1" = "-p" ]; then
    pts="$2"
    shift 2
  fi
  local desc="$1"
  shift
  _MAX=$((_MAX + pts))
  if ("$@") >/dev/null 2>&1; then
    _PTS=$((_PTS + pts))
    printf '  \033[32m✔\033[0m %s\n' "$desc"
  else
    _FAILED=$((_FAILED + 1))
    printf '  \033[31m✘\033[0m %s\n' "$desc"
  fi
}

section() { printf '\n\033[1m%s\033[0m\n' "$*"; }

# summary – prints the score; exit code 0 only with full marks
summary() {
  local pct=0
  [ "$_MAX" -gt 0 ] && pct=$((_PTS * 100 / _MAX))
  printf '\n\033[1mScore: %s/%s pts (%s%%)\033[0m\n' "$_PTS" "$_MAX" "$pct"
  if [ -n "${CKAD_RESULT_FILE:-}" ]; then
    printf '%s %s\n' "$_PTS" "$_MAX" >"$CKAD_RESULT_FILE"
  fi
  [ "$_FAILED" -eq 0 ]
}

# --- predicates for use with check ---

# jp NS RESOURCE JSONPATH – prints the value (NS="-" for cluster-scoped resources)
jp() {
  if [ "$1" = "-" ]; then
    kubectl get "$2" -o jsonpath="$3" 2>/dev/null
  else
    kubectl -n "$1" get "$2" -o jsonpath="$3" 2>/dev/null
  fi
}
# jp_eq NS RESOURCE JSONPATH EXPECTED
jp_eq() { [ "$(jp "$1" "$2" "$3")" = "$4" ]; }
# jp_match NS RESOURCE JSONPATH REGEX(ERE)
jp_match() { jp "$1" "$2" "$3" | grep -Eq -- "$4"; }
# exists NS RESOURCE
exists() {
  if [ "$1" = "-" ]; then kubectl get "$2" >/dev/null 2>&1; else kubectl -n "$1" get "$2" >/dev/null 2>&1; fi
}
not_exists() { ! exists "$@"; }

# deploy_ready NS NAME [REPLICAS] – all replicas ready (and optionally exactly REPLICAS)
deploy_ready() {
  local want ready
  want="$(jp "$1" "deployment/$2" '{.spec.replicas}')"
  ready="$(jp "$1" "deployment/$2" '{.status.readyReplicas}')"
  [ -n "$want" ] && [ "$want" = "${ready:-0}" ] && { [ -z "${3:-}" ] || [ "$want" = "$3" ]; }
}
# pod_ready NS NAME
pod_ready() { jp_eq "$1" "pod/$2" '{.status.conditions[?(@.type=="Ready")].status}' True; }
# pods_ready NS SELECTOR [MIN] – at least MIN (default 1) ready Pods, all of them Ready
pods_ready() {
  local states n
  states="$(kubectl -n "$1" get pods -l "$2" -o jsonpath='{range .items[*]}{.status.conditions[?(@.type=="Ready")].status}{"\n"}{end}' 2>/dev/null)"
  n="$(printf '%s\n' "$states" | grep -c True)"
  [ "$n" -ge "${3:-1}" ] && ! printf '%s\n' "$states" | grep -q False
}

# live_pod NS SELECTOR – the name of the first running Pod that is not being deleted
live_pod() {
  kubectl -n "$1" get pods -l "$2" --field-selector=status.phase=Running \
    -o jsonpath='{range .items[*]}{.metadata.name} {.metadata.deletionTimestamp}{"\n"}{end}' 2>/dev/null |
    awk 'NF==1 { print $1; exit }'
}

# can_i NS WHO VERB RESOURCE – e.g. can_i app system:serviceaccount:app:bot list pods
can_i() { [ "$(kubectl auth can-i "$3" "$4" -n "$1" --as="$2" 2>/dev/null)" = "yes" ]; }
cannot_i() { ! can_i "$@"; }

# file_has FILE REGEX(ERE) – the file exists and contains a match
file_has() { [ -s "$1" ] && grep -Eq -- "$2" "$1"; }
# file_eq FILE TEXT – the file content (ignoring whitespace) equals TEXT
file_eq() { [ -f "$1" ] && [ "$(tr -d '[:space:]' <"$1")" = "$(printf '%s' "$2" | tr -d '[:space:]')" ]; }

# http_from NS "labels" URL – sends a GET from a temporary Pod in NS (with the labels), prints the body
# Returns 0 = response received, 1 = no response (e.g. blocked), 2 = the probe Pod could not be started.
# The Pod complies with the PSA "restricted" profile and has requests/limits, so it also works in namespaces with a quota.
http_from() {
  local ns="$1" labels="${2:-}" url="$3" name="ckad-probe-$RANDOM$RANDOM" lbl="" rc
  if [ -n "$labels" ]; then
    lbl="$(printf '%s' "$labels" | tr ',' '\n' | sed 's/^\([^=]*\)=\(.*\)$/    \1: "\2"/')"
  fi
  kubectl -n "$ns" apply -f - >/dev/null 2>&1 <<EOF || return 2
apiVersion: v1
kind: Pod
metadata:
  name: $name
  labels:
    ckad-probe: "true"
$lbl
spec:
  automountServiceAccountToken: false
  terminationGracePeriodSeconds: 0
  securityContext:
    runAsNonRoot: true
    runAsUser: 65534
    seccompProfile: { type: RuntimeDefault }
  containers:
  - name: probe
    image: $PROBE_IMAGE
    command: ["sleep", "300"]
    resources:
      requests: { cpu: 10m, memory: 16Mi }
      limits: { cpu: 100m, memory: 32Mi }
    securityContext:
      allowPrivilegeEscalation: false
      capabilities: { drop: ["ALL"] }
EOF
  if ! kubectl -n "$ns" wait --for=condition=Ready "pod/$name" --timeout=60s >/dev/null 2>&1; then
    kubectl -n "$ns" delete pod "$name" --wait=false >/dev/null 2>&1
    return 2
  fi
  # up to 3 attempts: right after a change, NetworkPolicy/DNS/endpoints may need a moment to converge
  rc=1
  for _try in 1 2 3; do
    if kubectl -n "$ns" exec "$name" -- wget -qO- -T 3 "$url" 2>/dev/null; then
      rc=0
      break
    fi
    sleep 1
  done
  kubectl -n "$ns" delete pod "$name" --wait=false --grace-period=0 --force >/dev/null 2>&1
  return $rc
}
# http_ok NS "labels" URL [REGEX] – an HTTP 2xx response (and optionally the body matches REGEX)
http_ok() {
  local out
  out="$(http_from "$1" "$2" "$3")" || return 1
  [ -z "${4:-}" ] || printf '%s' "$out" | grep -Eq -- "$4"
}
# http_blocked NS "labels" URL – the connection does NOT get through (e.g. because of a NetworkPolicy)
# A probe that cannot even start is a failed check, not proof that traffic is blocked.
http_blocked() {
  http_from "$1" "$2" "$3" >/dev/null 2>&1
  [ $? -eq 1 ]
}

# ingress_ok HOST PATH [REGEX] – a request from the host through the Ingress controller (localhost:8080)
ingress_ok() {
  local out
  for _ in 1 2 3 4 5; do
    out="$(curl -fsS -m 3 -H "Host: $1" "http://localhost:8080$2" 2>/dev/null)" && break
    sleep 2
  done
  [ -n "$out" ] || return 1
  [ -z "${3:-}" ] || printf '%s' "$out" | grep -Eq -- "$3"
}
