#!/bin/sh
# tf [-p dir] <terraform args>             terraform under sops exec-env <dir>/secrets.sops.env
# tf [-p dir] tenant ...                  see tf-tenant
# <dir>: -p, else package.json .config.terraform.path, else $TF_ROOT, else "terraform".
set -e

eval $(
    zz-args "Terraform under sops exec-env, with tenant helpers" $0 "$@" <<-help
        p   path    root    Terraform directory (default: package.json .config.terraform.path, \$TF_ROOT, then 'terraform')
        #   args    args    terraform arguments, or: tenant init|plan|apply|output [tenant] / tenant set <tenant>
help
)

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

[ -n "$root" ] || root=$(jq -r '.config.terraform.path // empty' package.json 2>/dev/null || true)
root=${root:-${TF_ROOT:-terraform}}

quote() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }

tf() {
    args=
    for a in "$@"; do args="$args $(quote "$a")"; done
    sops exec-env "$root/secrets.sops.env" "terraform -chdir=$(quote "$root")$args"
}

if [ "$1" = "tenant" ]; then
    shift
    TF_ROOT=$root exec tf-tenant "$@"
fi

tf "$@"
