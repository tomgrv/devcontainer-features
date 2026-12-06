#!/bin/sh
# Installs zz-use + the common zz-* bundle, then execs this repo's main
# entrypoint (package.json "main", falling back to a root main.sh, or
# stopping if neither is found next to this script). See README.md.

set -eu

ZZ_SCRIPTS_REF="${ZZ_SCRIPTS_REF:-v6}"
ZZ_SCRIPTS_SETUP_URL="${ZZ_SCRIPTS_SETUP_URL:-https://raw.githubusercontent.com/tomgrv/scripts/${ZZ_SCRIPTS_REF}/setup.sh}"

# Downloaded to a temp file rather than piped straight into sh: a
# `curl | sh` pipeline's exit status is sh's, not curl's, so a failed
# download would otherwise go unnoticed under `set -e`.
ZZ_SCRIPTS_SETUP_TMP=$(mktemp)
trap 'rm -f "$ZZ_SCRIPTS_SETUP_TMP"' EXIT
curl -fsSL "$ZZ_SCRIPTS_SETUP_URL" -o "$ZZ_SCRIPTS_SETUP_TMP"
ZZ_ORIGIN_REF="$ZZ_SCRIPTS_REF" sh "$ZZ_SCRIPTS_SETUP_TMP"

ZZ_SCRIPTS_SETUP_DIR=$(cd "$(dirname "$0")" 2>/dev/null && pwd) || ZZ_SCRIPTS_SETUP_DIR=""

if [ -n "$ZZ_SCRIPTS_SETUP_DIR" ] && [ -f "$ZZ_SCRIPTS_SETUP_DIR/package.json" ]; then
  MAIN=$(sed -n 's/^[[:space:]]*"main"[[:space:]]*:[[:space:]]*"\(.*\)"[,]*[[:space:]]*$/\1/p' "$ZZ_SCRIPTS_SETUP_DIR/package.json" | head -n1)
  if [ -n "$MAIN" ] && [ -f "$ZZ_SCRIPTS_SETUP_DIR/$MAIN" ]; then
    exec sh "$ZZ_SCRIPTS_SETUP_DIR/$MAIN" "$@"
  fi
fi

if [ -n "$ZZ_SCRIPTS_SETUP_DIR" ] && [ -f "$ZZ_SCRIPTS_SETUP_DIR/main.sh" ]; then
  exec sh "$ZZ_SCRIPTS_SETUP_DIR/main.sh" "$@"
fi
