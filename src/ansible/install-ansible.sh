#!/bin/sh
set -e

### Ansible comes from devcontainers-extra/features/ansible and age + sops from the sops
### feature (both dependsOn): only the collection that reads sops files is added here.
ANSIBLE_COLLECTIONS_PATH=/usr/share/ansible/collections ansible-galaxy collection install community.sops
