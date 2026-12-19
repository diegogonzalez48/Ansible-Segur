# L2 · El primer playbook

!!! abstract "En 1 minut"
    Un playbook descriu un resultat. La primera vegada fa els canvis; la segona, si tot està bé, **no fa res**. D'això se'n diu ser *idempotent*, i és el que
    permet executar-lo cada nit sense por.

## Demo

<div class="demo" data-demo="l02-primer"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l02-primer.txt"
    ```

## El playbook

```yaml
--8<-- "exemples/playbooks/l02-primer.yml"
```

Llegeix-lo en veu alta: «als servidors del grup web, com a root: nginx present; nginx engegat, i també a cada arrencada».

## Llegir el resum

```text
web01 : ok=3  changed=2  unreachable=0  failed=0  skipped=0
```

| Paraula | Vol dir |
| --- | --- |
| `ok` | Ja era com havia de ser (o s'ha arreglat) |
| `changed` | S'ha hagut de canviar |
| `unreachable` | No s'hi ha pogut entrar |
| `failed` | Una tasca ha fallat, i en aquell servidor no es continua |

La **segona execució amb `changed=0`** és la prova que el playbook està ben fet. Fes-la sempre.

## Mirar abans de tocar

```bash
ansible-playbook playbooks/l04-plantilles.yml --check --diff
```

`--check` fa veure que executa, sense canviar res. `--diff` ensenya quines línies canviarien. En un servidor de debò, **primer això**.

!!! warning "`--check` no ho sap tot"
    La primera vegada, si una tasca instal·la un paquet i la següent n'engega el servei, en mode `--check` la segona falla: el servei encara no hi és. No és cap
    error del playbook.

## `command` no és idempotent

```yaml
- ansible.builtin.command: useradd anna      # la segona vegada, falla
- ansible.builtin.user: {name: anna}         # la segona vegada, no fa res
```

Abans de fer servir `command` o `shell`, busca si hi ha un mòdul: `ansible-doc -l | grep user`.

!!! danger "🔒 Seguretat: un playbook són canvis de root a molts equips"
    Un error es fa deu vegades en deu segons. Per això: `--check --diff` primer, després **un** servidor amb `-l web01`, i quan vagi bé, la resta.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `mapping values are not allowed` | Sagnat equivocat, o un `:` dins d'un text sense cometes | Posa el text entre cometes |
| Sempre surt `changed` | Fas servir `command` o `shell` | Un mòdul, o `changed_when` ([L5](l05-errors.md)) |
| `couldn't resolve module/action` | Falta la col·lecció o el nom està mal escrit | `ansible-doc nom.del.modul` |

## Comprova què has après

??? question "Algú ha aturat nginx a mà. Què farà el playbook?"
    Engegar-lo, i prou. El paquet ja hi és, i aquella tasca surt com a `ok`.

## Repte

Fes un playbook que instal·li `chrony` a tots els servidors. Executa'l dues vegades.

??? success "Solució"
    ```yaml
    - name: Hora correcta
      hosts: all
      become: true
      tasks:
        - name: Instal·la chrony
          ansible.builtin.package:
            name: chrony
            state: present
    ```
