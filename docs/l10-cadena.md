# L10 · Col·leccions de confiança

!!! abstract "En 1 minut"
    Ansible executa codi d'altres persones com a root a tots els teus servidors. Cal saber **què** instal·les, **quina versió** i **d'on** ve.

## Demo

<div class="demo" data-demo="l10-cadena"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l10-cadena.txt"
    ```

## Fixar versions

```yaml title="control/requirements.yml"
--8<-- "exemples/control/requirements.yml"
```

Els paquets de Python es fixen amb l'**empremta**. Si algú canvia el paquet al servidor de PyPI, la instal·lació s'atura:

```dockerfile
--8<-- "exemples/control/Dockerfile"
```

## Quina versió d'Ansible

Ansible **no té cap versió LTS**. Cada versió d'ansible-core té correccions durant uns 18 mesos.

| Versió | Fi de suport | On |
| --- | --- | --- |
| **2.22** | Maig de 2028 | La d'aquest curs |
| 2.21 | Novembre de 2027 | |
| 2.20 | Maig de 2027 | El paquet d'Ubuntu 26.04 |

Font: [calendari oficial](https://docs.ansible.com/ansible/latest/reference_appendices/release_and_maintenance.html), consultat el 19/12/2026.

## Abans d'afegir una col·lecció

1. Qui la manté? `ansible.*` i les dels fabricants són les més segures. Qualsevol persona pot publicar a Galaxy.
2. Quan es va actualitzar per última vegada?
3. Què fa? `grep -rn "shell\|get_url\|uri" ~/.ansible/collections/…`
4. La necessito, o hi ha un mòdul de sèrie?

Després d'instal·lar-la, comprova que els fitxers són els publicats:

```bash
ansible-galaxy collection verify -r /opt/requirements.yml -p /opt/colleccions
```

!!! danger "🔒 Seguretat: revisar el codi propi també compta"
    Qui pot fer un commit al repositori d'Ansible pot executar el que vulgui com a root a tots els servidors. Protegeix la branca principal i demana que una altra persona
    revisi cada canvi ([A3](ampliacio/a3-git.md)).

## Comprova què has après

??? question "Per què no és bona idea `version: \">=14.0.0\"`?"
    Perquè cada instal·lació pot portar un codi diferent, que ningú no ha revisat. Les versions es pugen a propòsit, després de provar-les.
