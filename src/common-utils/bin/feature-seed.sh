#!/bin/sh
# feature-seed <feature> [-l layers]: deploy a feature's config/seeds/<layer>/ trees into the current directory.
# Like stubs/, but copy-if-absent: a seed is a starting point the repo then owns, so an existing file is never merged or overwritten.
# Layers (comma-separated subfolders of config/seeds) let one feature pick its variant, e.g. an option's value.

. zz-colors

eval $(
    zz-args "Deploy a feature's seed files" $0 "$@" <<help
    s source    source      Force source directory
    l layers    layers      Comma-separated config/seeds subfolders (default: all of config/seeds)
    - arg       arg         Feature name
help
)

feature=$arg
if [ -z "$feature" ]; then
    echo "Usage: feature-seed <feature> [-l layers]${End}"
    exit 1
fi

source=${source:-/usr/local/share/$feature}
seeds=$source/config/seeds
if [ ! -d "$seeds" ]; then
    zz-log w "No seeds in {U $seeds}"
    exit 0
fi

for layer in $(echo "${layers:-.}" | tr ',' ' '); do
    if [ ! -d "$seeds/$layer" ]; then
        zz-log e "Unknown seed layer {B $layer} for {Purple $feature}"
        exit 1
    fi
    (cd "$seeds/$layer" && find . -type f | sed 's|^\./||') | while read -r file; do
        [ -e "$file" ] && continue
        mkdir -p "$(dirname "$file")" && cp -p "$seeds/$layer/$file" "$file" && zz-log - "Seeded {U $file}"
    done
done
