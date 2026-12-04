#!/bin/sh
set -e

echo "Activating feature 'ansible' (with age and sops)"

SOPS_VERSION="${SOPSVERSION:-latest}"

### Install ansible (pipx), age (apt)
apt-get update -y
apt-get install -y --no-install-recommends age pipx curl ca-certificates
PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin pipx install --include-deps ansible
ANSIBLE_COLLECTIONS_PATH=/usr/share/ansible/collections ansible-galaxy collection install community.sops

### Install sops (release binary)
arch=$(dpkg --print-architecture)
if [ "$SOPS_VERSION" = "latest" ]; then
    # No pipe: a failed lookup must abort here (set -e), not fall through to a 404 on ".../download/latest/".
    latest_url=$(curl --proto '=https' --tlsv1.2 -sSfL -o /dev/null -w '%{url_effective}' https://github.com/getsops/sops/releases/latest)
    SOPS_VERSION=${latest_url##*/}
fi
curl --proto '=https' --tlsv1.2 -sSfL -o /usr/local/bin/sops \
    "https://github.com/getsops/sops/releases/download/${SOPS_VERSION}/sops-${SOPS_VERSION}.linux.${arch}"
chmod +x /usr/local/bin/sops
