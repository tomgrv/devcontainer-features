#!/bin/sh

# Ensure this runs inside a git repository; nothing to do otherwise.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

# .gitattributes declares ".env.sops diff=sopsdiffer": register the driver so
# git diff shows decrypted content (https://getsops.io/docs/usage/common-operations/).
# Dotenv flags: sops cannot infer the format from the ".sops" extension.
git config diff.sopsdiffer.textconv 'sops decrypt --input-type dotenv --output-type dotenv' && zz-log s "Registered diff.sopsdiffer.textconv" || zz-log e "Failed to register diff.sopsdiffer.textconv"
