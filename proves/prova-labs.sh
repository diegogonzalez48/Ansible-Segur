#!/bin/bash
# prova-labs.sh — tot el curs amb Docker, com el farà l'alumnat. Esborra els seus contenidors en acabar.
set -Eeuo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../exemples"
titol() { printf '\n########## %s\n' "$*"; }
control() { docker compose exec -T control bash -c "$1" </dev/null; }
[[ ${MANTE:-} ]] || trap 'docker compose ps -a; docker compose down -v' EXIT

titol 'Laboratori'
./prepara.sh

titol 'Lab 1 · base segura, dues vegades'
control 'ansible-playbook lloc.yml'
control 'ansible-playbook lloc.yml' | tee /tmp/segona.txt
if grep -E 'changed=[1-9]' /tmp/segona.txt; then echo 'FALLA: la segona execució ha canviat coses'; exit 1; fi
control 'ansible-playbook playbooks/comprova.yml'

titol 'Demos'
python3 demos/demo.py --prova

titol 'Lab 3 · incident'
lab3-incident/prova.sh

titol 'Lab 4 · porpra'
lab4-porpra/ataca.sh vulnerable && exit 1 || [[ $? == 7 ]]      # tots set han de funcionar contra l'insegur
lab4-porpra/ataca.sh segur                                      # i cap contra el segur

titol 'Telegram'
../proves/prova-telegram.sh

titol 'Memòria'
docker stats --no-stream --format '{{.Name}} {{.MemUsage}}'
