#!/bin/bash
# prova-labs.sh — tot el curs amb Docker, com el farà l'alumnat. Esborra els seus contenidors en acabar.
set -uo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../exemples" || exit 1
fallades=0
titol() { printf '\n########## %s\n' "$*"; }
malament() { echo "FALLA: $*"; fallades=$((fallades + 1)); }
control() { docker compose exec -T control bash -c "$1" </dev/null; }
[[ ${MANTE:-} ]] || trap 'docker compose ps -a; docker compose down -v' EXIT

titol 'Laboratori'
./prepara.sh || exit 1

titol 'Lab 1 · base segura, dues vegades'
control 'ansible-playbook lloc.yml' || malament 'primera execució'
control 'ansible-playbook lloc.yml' | tee /tmp/segona.txt
! grep -E 'changed=[1-9]|failed=[1-9]' /tmp/segona.txt || malament 'la segona execució ha canviat coses'
control 'ansible-playbook playbooks/comprova.yml' || malament comprova

titol 'Demos'
python3 demos/demo.py --prova || malament demos

titol 'Lab 3 · incident'
lab3-incident/prova.sh || malament incident

titol 'Lab 4 · porpra'
lab4-porpra/ataca.sh vulnerable; [[ $? == 7 ]] || malament 'porpra, vulnerable'   # tots set han de funcionar contra l'insegur
lab4-porpra/ataca.sh segur || malament 'porpra, segur'                           # i cap contra el segur

titol 'Telegram'
../proves/prova-telegram.sh || malament telegram

titol 'Memòria'
docker stats --no-stream --format '{{.Name}} {{.MemUsage}}'

titol "$fallades blocs amb fallades"
exit "$((fallades > 0))"
