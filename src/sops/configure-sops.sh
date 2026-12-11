#!/bin/sh

### 1. Ensure .sops.yaml has a creation rule for *.priv-sops.<ext> text files, so the VS Code sops
###    extension (sops.creationEnabled) saves them as whole-file (binary) sops-encrypted text.
### 2. One-time migration: Doppler secrets -> age-encrypted .env.sops at the repo root.
###    Skipped when .env.sops exists, or when Doppler is missing/unauthenticated. Remove with doppler.
### Never fails the container start.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

### shortcut: fixed extension list, edit .sops.yaml to add more
priv_rule='\.priv-sops\.(txt|md|markdown|rst|log|csv|tsv|toml|conf|cfg|sh)$'

### age key: SOPS_AGE_KEY, else SOPS_AGE_KEY_FILE, else sops' default file. Sets $recipient, never generates.
age_recipient() {
    if [ -n "${SOPS_AGE_KEY:-}" ]; then
        recipient=$(printf '%s\n' "$SOPS_AGE_KEY" | age-keygen -y)
    else
        key_file="${SOPS_AGE_KEY_FILE:-$HOME/.config/sops/age/keys.txt}"
        [ -f "$key_file" ] && recipient=$(age-keygen -y "$key_file")
    fi
}

### Append a creation rule unless one for the same regex exists. Only touches a file whose
### last top-level key is creation_rules; otherwise warns.
add_rule() {
    grep -qF "$1" .sops.yaml 2>/dev/null && return 0
    if [ ! -f .sops.yaml ]; then
        printf 'creation_rules:\n' >.sops.yaml
    elif ! awk '/^[^ #-]/{k=$0} END{exit k!~/^creation_rules:/}' .sops.yaml; then
        zz-log w "Add a creation rule for {B $1} to .sops.yaml by hand."
        return 0
    fi
    printf '  - path_regex: %s\n    age: %s\n' "$1" "$recipient" >>.sops.yaml
}

recipient=
if command -v age-keygen >/dev/null 2>&1; then
    age_recipient
    [ -n "$recipient" ] && add_rule "$priv_rule"
fi

[ -f .env.sops ] && exit 0

if ! command -v sops >/dev/null 2>&1 || ! command -v age-keygen >/dev/null 2>&1; then
    zz-log w "sops/age not installed. Skipping Doppler migration."
    exit 0
fi

secrets=$(doppler secrets download --no-file --format env 2>/dev/null) || {
    zz-log w "Doppler unavailable or not logged in. Skipping .env.sops migration."
    exit 0
}

### generate the age key when missing
key_file="${SOPS_AGE_KEY_FILE:-$HOME/.config/sops/age/keys.txt}"
if [ -z "${SOPS_AGE_KEY:-}" ] && [ ! -f "$key_file" ]; then
    mkdir -p "$(dirname "$key_file")" && age-keygen -o "$key_file" 2>/dev/null
    zz-log w "Generated a new age key at {B $key_file}: back it up, it is the only way to decrypt .env.sops."
fi
age_recipient
[ -n "$recipient" ] || {
    zz-log e "No age recipient available. Skipping .env.sops migration."
    exit 0
}

add_rule '\.env\.sops$'

if printf '%s\n' "$secrets" | sops encrypt --input-type dotenv --output-type dotenv --filename-override .env.sops /dev/stdin >.env.sops.tmp; then
    mv .env.sops.tmp .env.sops
    zz-log s "Migrated Doppler secrets to {B .env.sops}. Commit it with .sops.yaml."
else
    rm -f .env.sops.tmp
    zz-log e "sops encryption failed. .env.sops not created."
fi
exit 0
