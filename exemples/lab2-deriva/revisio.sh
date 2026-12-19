#!/bin/bash
# revisio.sh — compara cada servidor amb el que diu lloc.yml i busca coses de més. No canvia res. Al node de control.
# Acaba amb codi 1 si hi ha troballes o servidors que no responen.
set -Eeuo pipefail
umask 077
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."
carpeta=informes/$(date +%Y-%m-%d_%H%M%S)
mkdir -p "$carpeta"
export ANSIBLE_STDOUT_CALLBACK=ansible.posix.json
ansible-playbook lloc.yml --check >"$carpeta/deriva.json" 2>"$carpeta/errors.txt" || true
ansible-playbook lab2-deriva/auditoria.yml >"$carpeta/auditoria.json" 2>>"$carpeta/errors.txt" || true
unset ANSIBLE_STDOUT_CALLBACK
python3 lab2-deriva/resumeix.py "$carpeta"
echo "Informe complet: $carpeta/informe.md"
# Avís opcional: només si hi ha un token configurat (annex de Telegram).
if [[ -s telegram/secret.yml ]]; then
  ansible-playbook telegram/avisa.yml -e "@$carpeta/resum.json" >/dev/null || echo "No s'ha pogut avisar per Telegram" >&2
fi
python3 -c 'import json, sys; r = json.load(open(sys.argv[1])); sys.exit(r["amb_troballes"] + r["no_respon"] > 0)' "$carpeta/resum.json"
