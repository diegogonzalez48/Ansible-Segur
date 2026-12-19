#!/bin/bash
# prepara.sh — deixa els servidors «bd» a punt i crea el secret xifrat de la versió segura. Al node de control.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
ansible bd -b -m ansible.builtin.copy -a 'dest=/usr/local/bin/crea-usuari mode=0755 src=crea-usuari' >/dev/null
ansible bd -b -m ansible.builtin.user -a 'name=tafaner shell=/bin/bash' >/dev/null
mkdir -p segur/vars
[[ -s segur/vars/secrets.yml ]] || {
  umask 077
  python3 -c 'import secrets; print("clau_bd:", secrets.token_urlsafe(18))' | ansible-vault encrypt --output segur/vars/secrets.yml
}
