#!/bin/sh
set -e

### The sops feature (dependsOn) already installed the latest sops; only a pinned
### version needs installing here, replacing it. Same download as src/ansible.
VERSION="${SOPSVERSION:-latest}"
[ "$VERSION" != "latest" ] || exit 0

arch=$(dpkg --print-architecture)
curl --proto '=https' --tlsv1.2 -sSfL -o /usr/local/bin/sops \
    "https://github.com/getsops/sops/releases/download/${VERSION}/sops-${VERSION}.linux.${arch}"
chmod +x /usr/local/bin/sops
