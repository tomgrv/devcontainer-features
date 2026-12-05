#!/bin/sh
set -e

#### Goto repository root
cd "$(git rev-parse --show-toplevel)" >/dev/null

if [ "$#" -eq 0 ]; then
    zz-log e "No command provided."
    exit 1
fi

if [ -z "$ZZ_SECRET" ]; then
    
    #### Load the SSH key into an agent, best-effort (does not block the command), then run "$@" as-is.
    #### Kept as an argv chain (no string rebuilding) so arguments with quotes, $, or backticks
    #### survive untouched all the way through to the command.
    if command -v ssh-agent >/dev/null 2>&1; then
        set -- ssh-agent sh -c 'echo "$SSH_PRIVATE_KEY" | ssh-add - 2>/dev/null; exec "$@"' sh "$@"
    else
        zz-log w "ssh-agent not installed. Skipping SSH key injection."
    fi

    if [ -f ./.env ]; then
        zz-log i "Loading root .env."
        set -- npx --yes dotenv-cli -e ./.env -- "$@"
    else
        zz-log w "No root .env found. Skipping dotenv injection."
    fi

    if [ -f ./.env.sops ] && command -v sops >/dev/null 2>&1; then
        zz-log i "Decrypting .env.sops with sops/age. Injecting secrets."
        #### sops exec-env takes one command string, so single-quote each argument to keep it intact
        cmd=
        for arg in "$@"; do
            cmd="$cmd '$(printf %s "$arg" | sed "s/'/'\\\\''/g")'"
        done
        set -- sops exec-env ./.env.sops "exec$cmd"
    else
        zz-log w "No .env.sops (or sops not installed). Skipping secret injection."
    fi
fi

exec env ZZ_SECRET=true "$@"
