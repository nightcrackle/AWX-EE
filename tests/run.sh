#!/bin/bash
# Runs playbook.yml in image $1 the way AWX 24.6.1 runs a job: both collection path variables set,
# the project's collections in /runner/requirements_collections. Prints the playbook's output.
set -euo pipefail
paths='/runner/requirements_collections:~/.ansible/collections:/usr/share/ansible/collections'
docker run --rm --tmpfs /runner:mode=1777 -v "$(cd "$(dirname "$0")" && pwd):/tests:ro" \
  -e ANSIBLE_COLLECTIONS_PATHS="$paths" -e ANSIBLE_COLLECTIONS_PATH="$paths" "$1" \
  bash -c 'ansible-galaxy collection install -p /runner/requirements_collections community.general >/tmp/galaxy.log 2>&1 \
             || { cat /tmp/galaxy.log; exit 1; }
           ansible-playbook -i /tests/inventory.ini /tests/playbook.yml 2>&1'
