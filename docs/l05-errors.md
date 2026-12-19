# L5 · Quan alguna cosa falla

!!! abstract "En 1 minut"
    Un canvi dolent no ha de fer caure el servei ni arribar a tots els servidors. Es fa **d'un en un**, es **comprova** i, si falla, es **desfà**.

## Demo

<div class="demo" data-demo="l05-errors"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l05-errors.txt"
    ```

## El patró

```yaml
--8<-- "exemples/playbooks/l05-errors.yml"
```

| Part | S'executa |
| --- | --- |
| `block` | Sempre, fins que alguna tasca falla |
| `rescue` | Només si el `block` ha fallat |
| `always` | Passi el que passi |

## De quants en quants

| Opció | Efecte |
| --- | --- |
| `serial: 1` | D'un en un |
| `serial: [1, 3, "100%"]` | Un, després tres, després tots |
| `max_fail_percentage: 20` | Atura't si en falla més d'un 20 % |
| `any_errors_fatal: true` | Si en falla un, atura't a tots |

## Decidir què és un error

```yaml
- name: Hi ha comptes sense contrasenya?
  ansible.builtin.command:
    argv: [awk, "-F:", '$2 == "" {print $1}', /etc/shadow]
  register: buides
  changed_when: false                          # només mira
  failed_when: buides.stdout | length > 0      # és un error si en surt algun
```

!!! danger "🔒 Seguretat: `ignore_errors` amaga coses"
    Si una tasca de seguretat falla i l'ignores, el resum surt verd i el servidor no està protegit. Fes servir `failed_when` amb una condició concreta, o `rescue`.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| Tots els servidors han caigut alhora | Sense `serial` | Afegeix-lo als canvis delicats |
| `rescue` no s'activa | El servidor era `unreachable`, que no és `failed` | `ignore_unreachable`, o mira-ho a part |
| El playbook surt verd amb un servei trencat | Ningú no comprova el servei | Una tasca `uri` o `wait_for` al final |

## Comprova què has après

??? question "Amb `serial: 1` i dos servidors, el primer falla. Què passa amb el segon?"
    No es toca. Tots els servidors del primer grup han fallat, i Ansible s'atura.
