#!/bin/sh

# Ensure this runs inside a git repository; nothing to do otherwise.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
cd "$repo_root" || exit 0

# .gitattributes declares "*.json merge=json" and "*.yaml/*.yml merge=yaml",
# but a merge driver name is only meaningful once registered under
# merge.<name>.driver in git config — without this, git silently falls
# back to its default 3-way text merge on conflicts. json-merge/yaml-merge
# take (target, source): %A already holds "ours" and is merged in place, %B is
# "theirs", and -b %O names the common ancestor. "theirs" wins where both sides
# changed a value. When the tool fails (JSON with comments, for one), git's own
# text merge runs instead, so the file gets conflict markers and keeps both sides.
git config merge.json.driver 'json-merge -b %O %A %B || git merge-file %A %O %B' && zz-log s "Registered merge.json.driver" || zz-log e "Failed to register merge.json.driver"
git config merge.yaml.driver 'yaml-merge -b %O %A %B || git merge-file %A %O %B' && zz-log s "Registered merge.yaml.driver" || zz-log e "Failed to register merge.yaml.driver"
