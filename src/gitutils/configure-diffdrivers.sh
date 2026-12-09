#!/bin/sh

# Ensure this runs inside a git repository; nothing to do otherwise.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

# .gitattributes declares ".env.sops diff=sops": register the driver so
# diffs show decrypted content instead of ciphertext. Language drivers
# (diff=markdown, diff=php...) are built into git and need no config.
# textconv is read-only: it never writes plaintext to the repository.
git config diff.sops.textconv 'sops decrypt --input-type dotenv --output-type dotenv' && zz-log s "Registered diff.sops.textconv" || zz-log e "Failed to register diff.sops.textconv"
git config diff.sops.cachetextconv false
