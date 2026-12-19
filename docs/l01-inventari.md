# L1 · Inventari i ordres soltes

!!! abstract "En 1 minut"
    L'inventari diu **quins** servidors hi ha i **a quins grups** pertanyen. Amb això ja pots fer una pregunta a tots alhora, sense escriure cap playbook.

## Demo

<div class="demo" data-demo="l01-inventari"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l01-inventari.txt"
    ```

## L'inventari del laboratori

```yaml
--8<-- "exemples/inventari/servidors.yml"
```

Un servidor pot ser a més d'un grup. Els grups responen a dues preguntes: **què fa** (`web`, `bd`) i **què és** (`ubuntu`, `alma`).

## Triar servidors

| Patró | Vol dir |
| --- | --- |
| `web` | Els del grup `web` |
| `web:bd` | Els de `web` i els de `bd` |
| `'bd:&alma'` | Els que són a tots dos grups |
| `'all:!web'` | Tots, menys els de `web` |
| `playbook.yml -l web01` | El playbook, només en aquell servidor |

Posa cometes simples: per a Bash, `&` i `!` volen dir altres coses.

## Ordres soltes

```bash
ansible all -m command -a "uptime -p"           # una ordre
ansible all -m setup -a "filter=ansible_mem*"   # informació del servidor
ansible web -b -m service -a "name=nginx state=restarted"
```

`-m` és el mòdul, `-a` els valors i `-b` (*become*) vol dir «com a root». Van bé per **mirar**. Per **canviar** coses, escriu un playbook: queda apuntat què
has fet i es pot repetir.

## On van les variables

```text
inventari/
├── servidors.yml
├── group_vars/
│   ├── all/          per a tothom
│   ├── web/          per als del grup web
│   └── bd/
└── host_vars/        per a un servidor concret
```

El més concret guanya: un valor de `host_vars` passa per davant d'un de `group_vars/web`, i aquest, d'un de `group_vars/all`.

!!! danger "🔒 Seguretat: l'inventari és un mapa"
    Diu quins servidors hi ha, com es diuen, per on s'hi entra i amb quin usuari. Guarda'l en un **repositori privat**. I no hi escriguis mai
    `ansible_password` o `ansible_become_password` en text: per a això hi ha [Vault](l07-vault.md).

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Could not match supplied host pattern` | El grup està mal escrit | `ansible-inventory --graph` |
| `Missing sudo password` | El compte necessita contrasenya per fer `sudo` | `-K`, o un permís acotat ([L8](l08-acces.md)) |
| Una variable no té el valor que esperes | N'hi ha una altra de més concreta | `ansible-inventory --host web01` |

## Comprova què has après

??? question "Com reiniciaries nginx només als servidors web que són AlmaLinux?"
    `ansible 'web:&alma' -b -m service -a "name=nginx state=restarted"`

## Repte

Digues quanta memòria lliure té cada servidor, amb una sola ordre.

??? success "Solució"
    ```bash
    ansible all -m setup -a "filter=ansible_memfree_mb"
    ```
