#!/bin/sh
set -e

### Install age (apt) and sops (release binary) for the `secret` helper.
### Mirrors src/ansible/install-ansible.sh without pulling in Ansible.
apt-get update -y
apt-get install -y --no-install-recommends age curl ca-certificates

arch=$(dpkg --print-architecture)
version="${SOPSVERSION:-latest}"
if [ "$version" = "latest" ]; then
    # No pipe: a failed lookup must abort here (set -e), not fall through to a 404 on ".../download/latest/".
    latest_url=$(curl --proto '=https' --tlsv1.2 -sSfL -o /dev/null -w '%{url_effective}' https://github.com/getsops/sops/releases/latest)
    version=${latest_url##*/}
fi
curl --proto '=https' --tlsv1.2 -sSfL -o /usr/local/bin/sops \
    "https://github.com/getsops/sops/releases/download/${version}/sops-${version}.linux.${arch}"
chmod +x /usr/local/bin/sops
