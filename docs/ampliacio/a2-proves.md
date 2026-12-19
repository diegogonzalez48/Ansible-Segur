# A2 · Provar els rols

!!! abstract "En 1 minut"
    **ansible-lint** llegeix el codi i avisa dels errors coneguts. **Molecule** aplica el rol en contenidors nous, comprova que la segona vegada no canvia res i ho
    esborra tot.

## ansible-lint

```bash
ansible-lint lloc.yml rols
```

| Regla | Per què |
| --- | --- |
| `risky-file-permissions` | Un fitxer sense `mode` pot quedar llegible per a tothom |
| `no-changed-when` | Un `command` que sempre diu `changed` amaga els canvis de debò |
| `risky-shell-pipe` | Si falla la primera part d'una canonada, no te n'assabentes |
| `package-latest` | Cada dia s'instal·la una versió diferent |
| `no-log-password` | Una contrasenya dins d'un bucle pot sortir al registre |

Quan una regla no toca, es diu **per què** a la mateixa línia: `# noqa: no-handler (aquí es vol ara, i no al final)`.

## Molecule

Al teu equip, no al node de control, perquè ha de poder parlar amb Docker:

```bash
python3 -m venv ~/molecule && . ~/molecule/bin/activate
pip install ansible-core==2.22.1 molecule==26.12.0 requests
ansible-galaxy collection install ansible.posix:2.2.2 community.general:14.1.0 community.docker:5.4.1
cd exemples/rols/base_segura
molecule test
```

| Pas | Fa |
| --- | --- |
| `create` | Dos contenidors nous, Ubuntu i AlmaLinux |
| `converge` | Aplica el rol |
| `idempotence` | El torna a aplicar: ha de sortir `changed=0` |
| `verify` | Comprova el resultat |
| `destroy` | Ho esborra |

La comprovació no mira si les tasques han anat bé, sinó **si el servidor ha quedat bé**:

```yaml
--8<-- "exemples/rols/base_segura/molecule/default/verify.yml"
```

Mentre desenvolupes: `molecule converge`, canvies el rol, `molecule converge`, `molecule verify`. Els contenidors no s'esborren fins que no dius `molecule destroy`.

!!! warning "Un contenidor no és una màquina"
    No té nucli propi. Les tasques d'`auditd` i `sysctl` se salten, i per tant **aquestes proves no les cobreixen**. Cal provar-les en una màquina virtual.

## Comprova què has après

??? question "`converge` va bé i `idempotence` falla. Què vol dir?"
    Que alguna tasca canvia coses cada vegada. Sol ser un `command` sense `changed_when` o una plantilla amb la data a dins.
