# L6 · Rols i col·leccions

!!! abstract "En 1 minut"
    Un **rol** és un playbook ordenat en carpetes, a punt per fer-lo servir a molts llocs. Una **col·lecció** és un paquet de mòduls i rols que es
    baixa amb una versió concreta.

## Demo

<div class="demo" data-demo="l06-rols"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l06-rols.txt"
    ```

## Les carpetes d'un rol

| Carpeta | Què hi va |
| --- | --- |
| `tasks/` | El que fa. Comença per `main.yml` |
| `defaults/` | Valors que es poden canviar des de l'inventari |
| `vars/` | Valors interns, que no s'haurien de canviar |
| `templates/`, `files/` | Plantilles i fitxers |
| `handlers/` | Els handlers |
| `meta/` | Autor, plataformes i dependències |
| `molecule/` | Les proves ([A2](ampliacio/a2-proves.md)) |

## `lloc.yml`: la veritat de tota l'empresa

```yaml
--8<-- "exemples/lloc.yml"
```

Un sol fitxer que diu com ha d'estar tot. Si un servidor s'espatlla, en fas un de nou, l'afegeixes a l'inventari i executes això.

## Els valors per defecte

```yaml
--8<-- "exemples/rols/base_segura/defaults/main.yml"
```

Totes les variables comencen amb el nom del rol. Així no xoquen amb les d'un altre.

## Parts diferents per a cada sistema

```yaml
--8<-- "exemples/rols/base_segura/tasks/main.yml"
```

`import_tasks` s'afegeix en llegir el fitxer; `include_tasks`, mentre s'executa, i per això pot fer servir un fet dins del nom.

!!! danger "🔒 Seguretat: un rol baixat és codi que s'executa com a root"
    Abans de fer servir un rol d'internet, llegeix-lo. Mira sobretot `shell`, `command`, `get_url` i `uri`, i fixa'n la versió. N'hi ha més a
    [L10](l10-cadena.md).

## Comprova què has après

??? question "Vull que un servidor tingui un port més obert que la resta. Edito el rol?"
    No. Es posa a `host_vars/aquell-servidor/`. El rol no hauria de saber com es diuen els teus servidors.
