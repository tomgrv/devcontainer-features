#!/bin/sh

# zz-use tf (and its tf-tenant-* peers) from https://github.com/tomgrv/scripts.
# No zz-use bootstrap needed: this feature depends on common-utils (see
# devcontainer-feature.json's dependsOn), whose own install.sh already put
# zz-use on PATH before feature-install runs this install-*.sh.

### tf first shipped in tomgrv/scripts v6.1.0, hence v6 (common-utils still pins v3).
### Override with ZZ_ORIGIN_REF.
export ZZ_ORIGIN_REF="${ZZ_ORIGIN_REF:-v6}"

zz-use tf
