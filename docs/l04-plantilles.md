# L4 · Plantilles i handlers

!!! abstract "En 1 minut"
    Una **plantilla** és un fitxer de configuració amb forats. Un **handler** és una tasca que només s'executa si alguna cosa ha canviat, com recarregar un servei.

## Demo

<div class="demo" data-demo="l04-plantilles"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l04-plantilles.txt"
    ```

## La plantilla

```jinja
--8<-- "exemples/plantilles/intranet.conf.j2"
```

I el playbook que la fa servir:

```yaml
--8<-- "exemples/playbooks/l04-plantilles.yml"
```

| Jinja | Fa |
| --- | --- |
| `{{ web_port }}` | Escriu el valor |
| `{% for u in usuaris %}…{% endfor %}` | Repeteix |
| `{% if x %}…{% endif %}` | Escriu-ho només si es compleix |
| `{{ llista | join(', ') }}` | Un filtre: transforma el valor |

## Com funciona un handler

1. La tasca acaba en `changed` i el **notifica**.
2. Ansible se l'apunta.
3. S'executa **una sola vegada**, al final, encara que l'hagin avisat cinc tasques.

Si la configuració no canvia, el servei no es recarrega. Per això pots executar el playbook en hores de feina.

## Comprovar abans d'escriure

```yaml
- ansible.builtin.template:
    src: sudoers.j2
    dest: /etc/sudoers.d/10-administradors
    mode: "0440"
    validate: visudo -cf %s
```

Amb `validate`, Ansible escriu el fitxer a part, el comprova i només el posa al seu lloc si és correcte.

!!! danger "🔒 Seguretat: `validate` als fitxers que et poden deixar fora"
    Un error a `sudoers` o a la configuració de SSH et tanca la porta de tots els servidors alhora. Amb `visudo -cf %s` i `sshd -t -f %s` això no passa.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| El handler no s'executa | El nom de `notify` no és exactament el mateix | Copia'l i enganxa'l |
| La configuració és nova i el servei, no | Una tasca posterior ha fallat abans del handler | `--force-handlers`, o torna a executar i recarrega |
| Salts de línia de més | Els blocs `{% %}` | `{%- -%}`, o posa'ls sols a la línia |

## Comprova què has après

??? question "Tres tasques notifiquen «Recarrega nginx» i dues acaben en `changed`. Quantes vegades es recarrega?"
    Una, al final.
