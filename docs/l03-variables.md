# L3 · Variables, condicions i bucles

!!! abstract "En 1 minut"
    Amb variables, el mateix playbook serveix per a servidors diferents. Els **fets** (*facts*) són el que Ansible esbrina sol de cada servidor: sistema,
    memòria, xarxa.

## Demo

<div class="demo" data-demo="l03-variables"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l03-variables.txt"
    ```

## El playbook

```yaml
--8<-- "exemples/playbooks/l03-variables.yml"
```

## Els fets

```yaml
ansible_facts['distribution']      # Ubuntu, AlmaLinux
ansible_facts['os_family']         # Debian, RedHat
ansible_facts['memtotal_mb']
```

A molts exemples trobaràs `ansible_distribution`, sense `ansible_facts`. És la manera antiga. Aquest curs la té desactivada a `ansible.cfg` perquè t'acostumis a la
nova.

## Condicions i bucles

| Vull | Escric |
| --- | --- |
| Només en una família | `when: ansible_facts['os_family'] == 'RedHat'` |
| Només en un grup | `when: "'bd' in group_names"` |
| Repetir per a cada element | `loop: "{{ llista }}"`, i `item` a dins |
| Un resum net | `loop_control: {label: "{{ item.nom }}"}` |

A `when` **no** es posen les claus `{{ }}`: ja és una expressió.

## Qui guanya?

De menys a més força:

1. `defaults/` d'un rol
2. `group_vars/all` → `group_vars/grup` → `host_vars`
3. `vars:` del playbook
4. `-e` a la línia d'ordres, que guanya sempre

!!! danger "🔒 Seguretat: les dades de fora no són de fiar"
    Una variable que ve d'un full de càlcul, d'un formulari o d'un altre servidor pot portar qualsevol cosa. Si la poses dins de `shell`, s'executa com a root.
    Passa-la sempre a un **mòdul**, que la tracta com a text. Al [lab 4](labs/lab4-porpra.md) ho aprofitaràs per entrar.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `'x' is undefined` | La variable no existeix en aquell servidor | `x | default('valor')` |
| `yes` es converteix en `True` | YAML ho interpreta | Cometes: `"yes"` |
| Permisos estranys en un fitxer | `mode: 644` sense cometes ni zero | `mode: "0644"` |

## Comprova què has après

??? question "`web_port` val 8080 a `group_vars/web` i executes amb `-e web_port=9090`. Quin val?"
    9090. El que es posa amb `-e` passa per davant de tot.
