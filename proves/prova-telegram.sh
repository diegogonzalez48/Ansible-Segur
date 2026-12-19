#!/bin/bash
# prova-telegram.sh — l'annex de Telegram contra un servidor de mentida: que arribi, i que el token no surti enlloc.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../exemples"
docker compose cp ../proves/telegram_fals.py control:/tmp/ 2>/dev/null
docker compose exec -T control bash -s <<'DINS'
set -Eeuo pipefail
cd /tmp; rm -f rebuts.txt
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes -keyout tg.key -out tg.crt -days 2 \
  -subj /CN=localhost -addext subjectAltName=DNS:localhost 2>/dev/null
python3 telegram_fals.py 8443 tg.crt tg.key rebuts.txt & servidor=$!
trap 'kill $servidor' EXIT
sleep 1
export SSL_CERT_FILE=/tmp/tg.crt
cd /curs
secret() { printf 'telegram_token: "%s"\ntelegram_xat: "42"\n' "$1" >/tmp/secret.yml; ansible-vault encrypt /tmp/secret.yml >/dev/null 2>&1; }
resum='{"total": 4, "be": 3, "amb_troballes": 1, "troballes": 2, "no_respon": 0}'
sed 's#\[secret.yml\]#[/tmp/secret.yml]#' telegram/avisa.yml >/tmp/avisa.yml

secret '123456:BO-de-prova'
ansible-playbook /tmp/avisa.yml -e "$resum" -e telegram_host=localhost:8443 -vvv >/tmp/bo.txt 2>&1
grep -q 'Avís enviat' /tmp/bo.txt; grep -q '3 bé · 1 amb troballes' /tmp/rebuts.txt
echo 'ok  el missatge arriba'; cat /tmp/rebuts.txt

secret '123456:DOLENT-de-prova'
ansible-playbook /tmp/avisa.yml -e "$resum" -e telegram_host=localhost:8443 -vvv >/tmp/mal.txt 2>&1
grep -q 'no ha acceptat' /tmp/mal.txt; echo 'ok  si Telegram diu que no, el playbook continua'
! grep -E '(BO|DOLENT)-de-prova' /tmp/bo.txt /tmp/mal.txt; echo 'ok  el token no surt ni amb -vvv'

# Per què cal no_log: el mateix, sense posar-l'hi.
sed '/no_log: true/d;/failed_when: false/d' /tmp/avisa.yml >/tmp/avisa-sense.yml
ansible-playbook /tmp/avisa-sense.yml -e "$resum" -e telegram_host=localhost:8443 >/tmp/sense.txt 2>&1 || true
grep -E 'url =|Failed' /tmp/sense.txt | head -n 4 || true
if grep -q 'DOLENT-de-prova' /tmp/sense.txt; then echo 'CONFIRMAT  sense no_log, el token surt a la pantalla quan falla'; else echo 'NO CONFIRMAT  sense no_log el token no surt'; fi
DINS
