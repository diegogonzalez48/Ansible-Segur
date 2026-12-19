#!/bin/bash
# prepara.sh — engega el laboratori, crea les claus i les reparteix. Es pot tornar a executar sempre que calgui.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
SERVIDORS=(web01 web02 bd01 bd02)
printf 'LAB_UID=%s\n' "$(id -u)" >.env
docker compose up -d --build --wait || { docker compose exec -T bd01 sh -c "systemctl --failed; journalctl -u ssh -n 20 --no-pager; systemctl is-enabled ssh; systemctl get-default; systemctl list-jobs; systemctl is-system-running; ls /etc/systemd/system/*.wants; journalctl -b --no-pager | tail -30"; exit 1; }
control() { docker compose exec -T control bash -c "$1" </dev/null; }

# La clau SSH i la contrasenya de Vault neixen al node de control i no en surten.
control 'cd ~/.claus; umask 077
  [[ -s id_ansible ]] || ssh-keygen -q -t ed25519 -N "" -C ansible@control -f id_ansible
  [[ -s vault.txt ]] || python3 -c "import secrets; print(secrets.token_urlsafe(32))" >vault.txt
  : >known_hosts'
publica=$(control 'cat ~/.claus/id_ansible.pub')
for s in "${SERVIDORS[@]}"; do
  docker compose exec -T "$s" bash -c 'install -d -m 700 -o ansible -g ansible ~ansible/.ssh
    cat >~ansible/.ssh/authorized_keys; chown ansible: ~ansible/.ssh/authorized_keys; chmod 600 ~ansible/.ssh/authorized_keys' <<<"$publica"
  # La clau del servidor es llegeix DINS del servidor, no per la xarxa: així no pot ser la d'un impostor.
  docker compose exec -T "$s" cat /etc/ssh/ssh_host_ed25519_key.pub </dev/null |
    awk -v s="$s" '{print s, $1, $2}' | docker compose exec -T control bash -c 'cat >>~/.claus/known_hosts'
done
control 'ansible all -m ansible.builtin.ping'
echo
echo "A punt. Entra al node de control amb:  docker compose exec control bash"
