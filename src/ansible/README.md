<!-- @format -->

# Ansible

Adds the `community.sops` collection on top of the published [`devcontainers-extra/features/ansible`](https://github.com/devcontainers-extra/features/tree/main/src/ansible) feature and the [`sops`](../sops/README.md) feature (age + sops), so playbooks can use age-encrypted secrets. This feature depends on both and installs neither.

## Quick Start — devcontainer.json

```json
"features": {
    "ghcr.io/tomgrv/devcontainer-features/ansible:11": {}
}
```

## Quick Install — console

```sh
npx tomgrv/devcontainer-features -- add ansible
# or, without node/npm:
curl -fsSL https://raw.githubusercontent.com/tomgrv/devcontainer-features/develop/setup.sh | sh -s -- add ansible
```

## Quick Install — npm

```sh
npm install --save-dev @tomgrv/devcontainer-features-ansible
```

## Versions

Pin Ansible with the `version` option of the `devcontainers-extra` ansible feature and sops with the `version` option of the [`sops`](../sops/README.md) feature, in your `devcontainer.json`. This feature no longer has a `sopsVersion` option.

Debian/Ubuntu only (`age` comes from apt).
