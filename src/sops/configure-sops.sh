#!/bin/sh

### One-time migration: Doppler secrets -> age-encrypted .env.sops at the repo root.
### Skipped when .env.sops exists, or when Doppler is missing/unauthenticated.
### Never fails the container start. Remove together with the doppler dependency.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

[ -f .env.sops ] && exit 0

if ! command -v sops >/dev/null 2>&1 || ! command -v age-keygen >/dev/null 2>&1; then
    zz-log w "sops/age not installed. Skipping Doppler migration."
    exit 0
fi

secrets=$(doppler secrets download --no-file --format env 2>/dev/null) || {
    zz-log w "Doppler unavailable or not logged in. Skipping .env.sops migration."
    exit 0
}

### age key: SOPS_AGE_KEY, else SOPS_AGE_KEY_FILE, else sops' default file (generated if absent)
if [ -n "${SOPS_AGE_KEY:-}" ]; then
    recipient=$(printf '%s\n' "$SOPS_AGE_KEY" | age-keygen -y)
else
    key_file="${SOPS_AGE_KEY_FILE:-$HOME/.config/sops/age/keys.txt}"
    if [ ! -f "$key_file" ]; then
        mkdir -p "$(dirname "$key_file")" && age-keygen -o "$key_file" 2>/dev/null
        zz-log w "Generated a new age key at {B $key_file}: back it up, it is the only way to decrypt .env.sops."
    fi
    recipient=$(age-keygen -y "$key_file")
fi
[ -n "$recipient" ] || {
    zz-log e "No age recipient available. Skipping .env.sops migration."
    exit 0
}

[ -f .sops.yaml ] || printf 'creation_rules:\n  - path_regex: \\.env\\.sops$\n    age: %s\n' "$recipient" >.sops.yaml

if printf '%s\n' "$secrets" | sops encrypt --input-type dotenv --output-type dotenv --filename-override .env.sops /dev/stdin >.env.sops.tmp; then
    mv .env.sops.tmp .env.sops
    zz-log s "Migrated Doppler secrets to {B .env.sops}. Commit it with .sops.yaml."
else
    rm -f .env.sops.tmp
    zz-log e "sops encryption failed. .env.sops not created."
fi
exit 0
