---
name: feature-ansible
description: Run Ansible playbooks with age-encrypted secrets managed by sops in dev containers.
---

<!-- @format -->

# ansible

## Description

Use this feature when an agent needs `ansible`, `age` or `sops` inside a dev container.

## Commands

- `ansible-playbook <playbook>` - Run a playbook.
- `age-keygen -o key.txt` - Generate an age key pair.
- `sops --encrypt --age <pubkey> -i secrets.yml` - Encrypt a file in place.
- `SOPS_AGE_KEY_FILE=key.txt sops -d secrets.yml` - Decrypt a file.
