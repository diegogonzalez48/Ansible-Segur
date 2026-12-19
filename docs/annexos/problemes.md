# B · Resolució de problemes

| Missatge | Causa | Solució |
| --- | --- | --- |
| `UNREACHABLE … Permission denied (publickey)` | Clau o compte equivocats | `ssh -v` amb la mateixa clau; mira `AllowUsers` |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | Servidor reinstal·lat o impostor | Compara la clau des de la consola. Al laboratori, `./prepara.sh` |
| `Missing sudo password` | El compte no té `NOPASSWD` | `-K` |
| `The module interpreter … was not found` | Una tasca amb `connection: local` fa servir el Python del servidor | `delegate_to: localhost` |
| `Failed to update apt cache` | Sense DNS o sense sortida | `getent hosts archive.ubuntu.com`. Has reiniciat `nftables`? |
| `'dict object' has no attribute …` | Un `register` d'una tasca que s'ha saltat | `x.stdout | default('')` |
| `template error … unexpected '}'` | `{{ }}` sense cometes a l'inici d'un valor | Tot entre cometes: `"{{ x }}"` |
| `Invalid vault password` | El fitxer de contrasenya és buit | Torna a executar `./prepara.sh` |
| Va molt lent | Una connexió nova per tasca | `pipelining = True` i `ControlPersist`, com a l'`ansible.cfg` del curs |

## Trobar l'error de debò

1. Llegeix **l'última** línia de `msg`. La resta sol ser context.
2. Executa només aquella tasca en un servidor: `-l web01 --start-at-task "Nom"`.
3. Mira les variables: una tasca `debug` amb `var: la_variable`.
4. Entra al servidor i fes-ho a mà. Si a mà tampoc no va, no és cosa d'Ansible.

## Començar de nou

```bash
docker compose down -v && ./prepara.sh
```
