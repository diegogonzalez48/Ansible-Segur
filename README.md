# Ansible segur

**🌐 Web: <https://diegogonzalez48.github.io/Ansible-Segur/>**

Curs d'**Ansible** amb demos i **seguretat des del primer playbook**: ansible-core 2.22 contra **Ubuntu 26.04 LTS**, **AlmaLinux 10** i **Windows Server 2025**. CFGS ASIX, perfil
professional en ciberseguretat (material de suport per a 0374, C037, C038, 0378 i 0379).

| Part | Contingut |
| --- | --- |
| [L0–L6](docs/l00-que-es.md) | Inventari, playbooks, variables, plantilles, errors, rols |
| [L7–L10](docs/l07-vault.md) | Vault, claus i privilegis, registres, col·leccions de confiança |
| [Labs 1–4](docs/labs/lab1-base.md) | Base segura, deriva, incident, exercici porpra |
| [A1–A3](docs/ampliacio/a1-windows.md) | Windows Server 2025, Molecule i ansible-lint, Git |
| [Telegram](docs/annexos/telegram.md) | Un resum cada nit, sense cap dada sensible |

## Engegar-ho

```bash
git clone https://github.com/diegogonzalez48/Ansible-Segur.git
cd Ansible-Segur/exemples
./prepara.sh                              # cal Docker 28 o posterior
docker compose exec control bash
ansible-playbook lloc.yml
```

## Proves

```bash
proves/prova-labs.sh                      # tot el curs; crea i esborra els seus contenidors
```

**Provat el 19/12/2026** amb Docker 29.4 a `ubuntu-26.04`: 12 demos, el rol dues vegades (la segona, sense canvis) i amb Molecule, l'incident amb canvi de claus, set atacs
contra els dos projectes del lab 4 i els avisos contra un Telegram de mentida. **Windows Server 2025**, a `windows-2025`, per SSH des de WSL.

**No provat:** `auditd` i els paràmetres del nucli del rol (els contenidors no en tenen), l'enviament a Telegram de debò, `ansible-pull` i Windows dins d'un domini.

`exemples/lab4-porpra/vulnerable/` és **insegur a propòsit**: només per al laboratori.

## Web i manteniment

Es genera amb [Zensical](https://zensical.org/) i es publica a GitHub Pages amb cada `push` a `main` (Settings → Pages → Source: GitHub Actions).

| Component | Versió | Fi de suport |
| --- | --- | --- |
| ansible-core | 2.22.1, a `exemples/control/requirements.txt` | Maig de 2028 |
| Col·leccions | A `exemples/control/requirements.yml` | — (actualització manual) |
| asciinema-player | 3.19.0, a `docs/assets/asciinema/` | — (actualització manual) |
| Zensical | 0.1.8 (beta, MIT) | — |

- `exemples.yml`: totes les proves, a cada canvi i l'1 de cada mes. `auditoria.yml`: `pip-audit`, ShellCheck i enllaços. Dependabot, cada dilluns.

Els dibuixos són a `docs/assets/images/` i es generen amb `python3 eines/dibuixos/genera.py` (només biblioteca estàndard). No es retoquen a mà.

Contingut: [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca).
