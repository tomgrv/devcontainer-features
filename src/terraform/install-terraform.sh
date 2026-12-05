#!/bin/sh
set -e

### Install Terraform (release zip, checksum verified). No upstream feature dependency:
### options cannot be forwarded to dependsOn features, so the version is installed here.
VERSION="${TERRAFORMVERSION:-latest}"

apt-get update -y
apt-get install -y --no-install-recommends curl ca-certificates unzip

if [ "$VERSION" = "latest" ]; then
    # No pipe into sed: a failed lookup must abort here (set -e).
    json=$(curl --proto '=https' --tlsv1.2 -sSfL https://checkpoint-api.hashicorp.com/v1/check/terraform)
    VERSION=$(printf '%s' "$json" | sed -n 's/.*"current_version":"\([^"]*\)".*/\1/p')
    [ -n "$VERSION" ] || { echo "install-terraform: cannot resolve the latest version" >&2 && exit 1; }
fi
VERSION=${VERSION#v}

arch=$(dpkg --print-architecture)
zip="terraform_${VERSION}_linux_${arch}.zip"
base="https://releases.hashicorp.com/terraform/${VERSION}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl --proto '=https' --tlsv1.2 -sSfL -o "$tmp/$zip" "$base/$zip"
curl --proto '=https' --tlsv1.2 -sSfL -o "$tmp/SHA256SUMS" "$base/terraform_${VERSION}_SHA256SUMS"
(cd "$tmp" && grep " $zip\$" SHA256SUMS | sha256sum -c -)
unzip -q -o "$tmp/$zip" terraform -d /usr/local/bin
chmod +x /usr/local/bin/terraform
