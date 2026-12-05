#!/bin/sh
# tf [-p dir] <terraform args>             terraform under sops exec-env <dir>/secrets.sops.env
# tf [-p dir] tenant init|plan|apply|output [tenant] [args]
# tf [-p dir] tenant set <tenant>          remember the tenant in <dir>/.tenant
# <dir>: -p, else package.json .config.terraform.path, else $TF_ROOT, else "terraform".
set -e

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

if [ "$1" = "-p" ]; then
    root=$2
    shift 2
else
    root=$(jq -r '.config.terraform.path // empty' package.json 2>/dev/null || true)
fi
root=${root:-${TF_ROOT:-terraform}}

quote() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }

tf() {
    args=
    for a in "$@"; do args="$args $(quote "$a")"; done
    sops exec-env "$root/secrets.sops.env" "terraform -chdir=$(quote "$root")$args"
}

if [ "$1" != "tenant" ]; then
    tf "$@"
    exit
fi

sub=${2:-}
[ $# -ge 2 ] && shift 2 || shift
if [ "$sub" = "set" ]; then
    case "${1:-}" in
    '' | *[!A-Za-z0-9._-]*) echo "tf: tenant set needs a plain tenant name" >&2 && exit 1 ;;
    esac
    printf '%s\n' "$1" >"$root/.tenant"
    exit
fi

# First arg is the tenant unless it is a flag; else use the one stored by "tenant set".
case "${1:-}" in
'' | -*) t=$(cat "$root/.tenant" 2>/dev/null || true) ;;
*) t=$1 && shift ;;
esac
[ -n "$t" ] || { echo "tf: no tenant given and none set (tf tenant set <name>)" >&2 && exit 1; }

case "$sub" in
init) tf init -reconfigure -backend-config=backend.hcl "-backend-config=tenants/$t/state.hcl" "$@" ;;
plan) tf plan -var-file=tenants/common.tfvars "-var-file=tenants/$t/tenant.tfvars" "-out=tenants/$t/tenant.tfplan" "$@" ;;
apply) tf apply "tenants/$t/tenant.tfplan" "$@" ;;
output) tf output "$@" ;;
*) echo "usage: tf tenant init|plan|apply|output|set [tenant] [args]" >&2 && exit 1 ;;
esac
