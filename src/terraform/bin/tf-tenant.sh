#!/bin/sh
# tf-tenant init|plan|apply|output [tenant] [args]   terraform for one tenant, via tf
# tf-tenant set [tenant]                             remember it in $TF_ROOT/.tenant (no tenant: forget it)
# Run as `tf tenant ...`, which resolves and exports TF_ROOT.
set -e

root=${TF_ROOT:-.}
sub=${1:-}
[ $# -ge 1 ] && shift

if [ "$sub" = "set" ]; then
    if [ -z "${1:-}" ]; then
        rm -f "$root/.tenant"
        exit
    fi
    case "$1" in
    *[!A-Za-z0-9._-]*) zz-log e "tenant set needs a plain tenant name" && exit 1 ;;
    esac
    printf '%s\n' "$1" >"$root/.tenant"
    exit
fi

# First arg is the tenant unless it is a flag; else use the one stored by "set".
case "${1:-}" in
'' | -*) tenant=$(cat "$root/.tenant" 2>/dev/null || true) ;;
*) tenant=$1 && shift ;;
esac
[ -n "$tenant" ] || { zz-log e "No tenant given and none set (tf tenant set <name>)" && exit 1; }

t="tenants/$tenant"
case "$sub" in
init) tf -p "$root" init -reconfigure -backend-config=backend.hcl "-backend-config=$t/state.hcl" "$@" ;;
plan) tf -p "$root" plan -var-file=tenants/common.tfvars "-var-file=$t/tenant.tfvars" "-out=$t/tenant.tfplan" "$@" ;;
apply) tf -p "$root" apply "$t/tenant.tfplan" "$@" ;;
output) tf -p "$root" output "$@" ;;
*) zz-log e "Usage: tf tenant init|plan|apply|output|set [tenant] [args]" && exit 1 ;;
esac
