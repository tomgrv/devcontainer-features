#!/bin/sh
# feature-variant <feature> [-v variants]: deploy a feature's seeds and variant files into the current directory.
# Feature root convention: stubs/ and seeds/ are the defaults; stubs-<name>/ and seeds-<name>/ belong to one variant
# (e.g. an option's value). feature-configure already deploys stubs/; this deploys the rest:
#   seeds/            always, copy-if-absent (a seed is a starting point the repo owns: never merged or overwritten)
#   seeds-<variant>/  copy-if-absent, for each variant in -v
#   stubs-<variant>/  through feature-configure, so merge/.clean rules are the same as stubs/
# -i: install mode, from the feature's install-*.sh with its -s/-t: copies seeds, seeds-* and stubs-* next to the
# installed stubs (feature-install itself only copies stubs, config and bin).

. zz-colors

eval $(
    zz-args "Deploy a feature's seeds and variant files" $0 "$@" <<help
    s source    source      Force source directory
    t target    target      Install target directory (with -i)
    i -         install     Install mode: copy seeds and variants to the target instead of deploying
    v variants  variants    Comma-separated variants to deploy (seeds/ is always deployed)
    - arg       arg         Feature name
help
)

feature=$arg
if [ -z "$feature" ]; then
    echo "Usage: feature-variant <feature> [-v variants]${End}"
    exit 1
fi

source=${source:-/usr/local/share/$feature}

if [ -n "$install" ]; then
    [ -n "$target" ] || exit 0
    for dir in "$source"/seeds "$source"/seeds-* "$source"/stubs-*; do
        [ -d "$dir" ] && cp -a "$dir" "$target/" && zz-log - "Copied {U $(basename "$dir")} to {U $target}"
    done
    exit 0
fi

# seed <dir>: copy-if-absent
seed() {
    [ -d "$1" ] || return 0
    (cd "$1" && find . -type f | sed 's|^\./||') | while read -r file; do
        [ -e "$file" ] && continue
        mkdir -p "$(dirname "$file")" && cp -p "$1/$file" "$file" && zz-log - "Seeded {U $file}"
    done
}

seed "$source/seeds"

for variant in $(echo "$variants" | tr ',' ' '); do
    if [ ! -d "$source/seeds-$variant" ] && [ ! -d "$source/stubs-$variant" ]; then
        zz-log e "Unknown variant {B $variant} for {Purple $feature}"
        exit 1
    fi
    seed "$source/seeds-$variant"
    if [ -d "$source/stubs-$variant" ]; then
        # feature-configure deploys <source>/stubs: present the variant's folder as that
        tmp=$(mktemp -d)
        cp -a "$source/stubs-$variant" "$tmp/stubs" && feature-configure -s "$tmp" "$feature"
        status=$?
        rm -rf "$tmp"
        [ $status -eq 0 ] || exit $status
    fi
done
