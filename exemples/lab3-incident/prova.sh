#!/bin/bash
# prova.sh — munta l'incident, hi respon i comprova que l'atacant ja no pot entrar. A l'equip amfitrió.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
control() { docker compose exec -T control bash -c "$1" </dev/null; }
entra() { control "for s in web01 web02 bd01 bd02; do ssh -F none -i $2 -o IdentitiesOnly=yes -o BatchMode=yes -o ControlPath=none -o UserKnownHostsFile=~/.claus/known_hosts $1@\$s true 2>/dev/null && echo \$s; done; true" | wc -l; }

control 'rm -rf informes/incident-joan /tmp/atacant*; ssh-keygen -q -t ed25519 -N "" -f /tmp/atacant; ansible all -b -m file -a "path=/root/incident-joan state=absent" >/dev/null
  ansible-playbook lab3-incident/prepara.yml | tail -n 6'
echo "L'atacant entra a $(entra joan /tmp/atacant) de 4 servidors"
[[ $(entra joan /tmp/atacant) == 4 ]]

control 'ansible-playbook lab3-incident/resposta.yml -e compte=joan'
n=$(entra joan /tmp/atacant); echo "Després de la resposta, l'atacant entra a $n de 4"; [[ $n == 0 ]]
control 'cd informes/incident-joan && ls && grep -h "/var/tmp/.actualitza" */estat.txt 2>/dev/null | head -n 2; find . -name empremtes.txt | wc -l'

control 'cp ~/.claus/id_ansible /tmp/vella && ansible-playbook lab3-incident/rota-clau.yml | tail -n 7'
n=$(entra ansible /tmp/vella); echo "La clau vella d'Ansible entra a $n de 4"; [[ $n == 0 ]]
control 'rm -f /tmp/vella; rm -rf ~/.ansible/cp; ansible all -m ping | grep -c SUCCESS' | grep -qx 4
control 'ansible-playbook lloc.yml | tail -n 6; ansible all -b -m user -a "name=joan state=absent remove=true force=true" >/dev/null'
