# L0 · Què és Ansible i el laboratori

!!! abstract "En 1 minut"
    Ansible posa els servidors **com tu dius que han d'estar**. Escrius el resultat que vols en un fitxer, i ell hi entra per SSH, mira què falta i
    ho arregla. No cal instal·lar-hi cap agent: n'hi ha prou amb SSH i Python.

## Demo

<div class="demo" data-demo="l00-laboratori"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l00-laboratori.txt"
    ```

## Per què, si ja sé fer guions?

| | Guió de Bash | Ansible |
| --- | --- | --- |
| **Dius** | Les passes: «instal·la, copia, reinicia» | El resultat: «instal·lat, amb aquest fitxer, engegat» |
| **Si ho executes dues vegades** | Pot fallar o repetir coses | No canvia res |
| **Deu servidors** | Un bucle que t'has de fer tu | Tots alhora, amb un resum |
| **Ubuntu i AlmaLinux** | Dos guions | El mateix fitxer |
| **Què ha canviat?** | No ho saps | T'ho diu línia per línia |

Bash continua sent millor per a una feina petita en un sol equip. Tens el [curs de Bash](https://diegogonzalez48.github.io/Bash-Segur/).

## Les peces

[![El node de control entra per SSH a cada servidor i torna ok o changed](assets/images/ansible-peces.svg){ width="800" loading=lazy }](assets/images/ansible-peces.svg)

| Paraula | Què és |
| --- | --- |
| **Node de control** | L'equip des d'on s'executa Ansible. Té les claus de tots els altres |
| **Inventari** | La llista de servidors, per grups |
| **Mòdul** | Una eina que sap fer una cosa: instal·lar un paquet, escriure un fitxer… |
| **Tasca** | Un mòdul amb els seus valors |
| **Playbook** | Un fitxer amb tasques i els servidors on s'apliquen |
| **Rol** | Un conjunt de tasques que es pot tornar a fer servir |
| **Col·lecció** | Un paquet de mòduls i rols |

## Engegar el laboratori

Cal Docker 28 o posterior en un Linux o una VM ([Docker CE segur](https://diegogonzalez48.github.io/Docker-CE-Segur/)). A Windows, amb WSL 2.

```bash
git clone https://github.com/diegogonzalez48/Ansible-Segur.git
cd Ansible-Segur/exemples
./prepara.sh
docker compose exec control bash
```

| Equip | Sistema | Grups |
| --- | --- | --- |
| `control` | Ubuntu 26.04 amb ansible-core 2.22 | — |
| `web01` | Ubuntu 26.04 | `web`, `ubuntu` |
| `web02` | AlmaLinux 10 | `web`, `alma` |
| `bd01` | Ubuntu 26.04 | `bd`, `ubuntu` |
| `bd02` | AlmaLinux 10 | `bd`, `alma` |

Els quatre servidors són contenidors amb `systemd` i SSH, com màquines petites. Tots junts ocupen **uns 250 MB de RAM** en repòs: n'hi ha prou amb un equip de
8 GB. No obren cap port al teu equip.

!!! info "I si ja tinc màquines de debò?"
    Serveixen igual. Canvia els noms i les adreces a `inventari/servidors.yml` i posa la teva clau pública al compte `ansible` de cada servidor.
    Comença sempre amb `--check` ([L2](l02-primer.md)).

!!! danger "🔒 Seguretat: el laboratori també compta"
    Els contenidors **no són privilegiats**. Fan servir `writable-cgroups` perquè hi funcioni `systemd` i `NET_ADMIN` per al tallafocs, i res més. Molts exemples
    que trobaràs per internet demanen `--privileged`, que dona al contenidor gairebé tot el poder sobre el teu equip.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `invalid --security-opt: "writable-cgroups=true"` | Docker massa antic | Actualitza'l |
| `UNREACHABLE` a tots | Els contenidors s'han tornat a crear i tenen claus noves | Torna a executar `./prepara.sh` |
| Ansible no fa cas d'`ansible.cfg` | Ets en una carpeta on pot escriure tothom | Al node de control ja està resolt amb `ANSIBLE_CONFIG` |

## Comprova què has après

??? question "Què cal instal·lar a un servidor Linux perquè Ansible el pugui gestionar?"
    Res d'Ansible. Només cal que hi hagi SSH i Python, que ja venen amb Ubuntu i AlmaLinux.
