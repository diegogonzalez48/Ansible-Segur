#!/bin/bash
# prova-windows.sh prepara|executa USUARI — la part de Linux de la prova de Windows, dins de WSL. La crida prova-windows.ps1.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../exemples"
export PATH=/opt/a/bin:$PATH:$HOME/.local/bin ANSIBLE_CALLBACK_RESULT_FORMAT=yaml ANSIBLE_CONFIG=/tmp/buit.cfg
: >"$ANSIBLE_CONFIG"          # sense l'ansible.cfg del laboratori, que és per als contenidors
case $1 in
  prepara)
    apt-get update -qq
    apt-get install -y -qq pipx openssh-client >/dev/null 2>&1
    pipx install -q uv==0.11.32 >/dev/null 2>&1
    uv venv -q --python 3.14 /opt/a
    uv pip install -q --python /opt/a/bin/python ansible-core==2.22.1
    ansible --version | head -n 1
    ansible-galaxy collection install ansible.windows:3.9.2 | tail -n 1
    install -d -m 700 ~/.claus
    ssh-keygen -q -t ed25519 -N '' -f ~/.claus/id_ansible
    ;;
  executa)
    awk '{print "localhost", $1, $2}' /mnt/c/ProgramData/ssh/ssh_host_ed25519_key.pub | tr -d '\r' >~/.claus/known_hosts
    o=(-i windows/inventari.yml -e ansible_host=localhost -e "ansible_user=$2"
       -e "ansible_ssh_common_args='-o UserKnownHostsFile=~/.claus/known_hosts -o StrictHostKeyChecking=yes'")
    ansible "${o[@]}" windows -m ansible.windows.win_ping
    ansible-playbook "${o[@]}" windows/windows.yml
    ansible-playbook "${o[@]}" windows/windows.yml | tee /tmp/segona.txt
    grep -qE 'changed=0 .*failed=0' /tmp/segona.txt && echo 'ok  la segona execució no canvia res'
    ;;
esac
