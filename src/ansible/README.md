<!-- @format -->

# Ansible

This feature installs [Ansible](https://docs.ansible.com/), [age](https://github.com/FiloSottile/age) and [sops](https://github.com/getsops/sops), plus the `community.sops` collection, so playbooks can use age-encrypted secrets.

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

## Options

| Options Id  | Description                                   | Type   | Default Value |
| ----------- | --------------------------------------------- | ------ | ------------- |
| sopsVersion | The version of sops to install (e.g. v3.9.4). | string | latest        |

Debian/Ubuntu only (`age` comes from apt).
