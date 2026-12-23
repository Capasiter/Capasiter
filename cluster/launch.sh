#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mode=${1:-check}
case "$mode" in check|deploy|verify) ;; *) echo 'Use check, deploy or verify' >&2; exit 2;; esac
ctx=$(kubectl config current-context)
echo "Current context is $ctx"
k(){ kubectl --context="$ctx" --request-timeout=20s "$@"; }
fail(){ echo "$*" >&2; exit 1; }
if [[ $mode != check ]]; then
  [[ -n "$ctx" && ${2:-} == "$ctx" ]] || fail 'Supply the intended context as argument two'
fi
rev=$(git rev-parse HEAD)
changes=$(git status --porcelain -- docs cluster kustomization.yaml)
[[ -z "$changes" ]] || fail 'Use a clean checkout'
kubectl kustomize . >/dev/null
if [[ $mode != verify ]]; then
  nodes=$(k get nodes --no-headers)
  echo "$nodes"
  [[ $(awk '$2=="Ready"{n++} END{print n+0}' <<<"$nodes") == 3 ]] || fail 'Expected three Ready schedulable nodes'
  ns=$(k get namespace portfolio --ignore-not-found -o name)
  [[ -z "$ns" ]] || fail 'Existing namespace. Inspect before proceeding.'
  existing=$(k -n argocd get applications.argoproj.io portfolio --ignore-not-found -o name)
  [[ -z "$existing" ]] || fail 'Existing application. Use verify after sync.'
  [[ $(git ls-remote https://github.com/Capasiter/Capasiter.git refs/heads/main | cut -f1) == "$rev" ]] || fail 'Checkout does not match upstream main'
  # Request one sync at the reviewed commit. No ongoing automatic sync or pruning.
  app=$(cat cluster/application.yaml
    printf '\noperation:\n  sync:\n    revision: "%s"\n    prune: false\n    syncOptions: [CreateNamespace=true]\n' "$rev")
  k create --dry-run=server -f - <<<"$app"
  if [[ $mode == check ]]; then echo 'Preflight passed. No changes made.'; exit 0; fi
  k create -f - <<<"$app"
fi
for attempt in {1..60}; do
  status=$(k -n argocd get applications.argoproj.io portfolio -o 'jsonpath={.status.operationState.phase}{" "}{.status.sync.revision}{" "}{.status.health.status}{" "}{.status.sync.status}')
  case "$status" in
    Failed*|Error*) fail 'Sync failed. Inspect portfolio in Argo CD.';;
    "Succeeded $rev Healthy Synced") break;;
  esac
  sleep 5
done
[[ $status == "Succeeded $rev Healthy Synced" ]] || fail "Check Argo CD status: $status"
k -n portfolio get pods -l app=portfolio -o wide
[[ $(k -n portfolio get deployment portfolio -o jsonpath='{.status.availableReplicas}') == 3 ]] || fail 'Expected three available replicas'
[[ $(k -n portfolio get service portfolio -o jsonpath='{.spec.type}') == ClusterIP ]] || fail 'Unexpected service type'
# Use the API service proxy to avoid creating a public listener.
for i in {1..10}; do
  k get --raw /api/v1/namespaces/portfolio/services/http:portfolio:http/proxy/ | cmp - docs/index.html || fail 'Service check failed. Check proxy permissions and response content.'
done
echo "PASS $rev | 3 available replicas | ClusterIP | 10 matching responses"
