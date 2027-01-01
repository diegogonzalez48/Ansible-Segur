# L7 · Secrets amb Vault

!!! abstract "En 1 minut"
    **Vault** xifra els fitxers amb secrets perquè puguin viure al repositori. Ansible els desxifra en memòria. Tota la seguretat depèn d'**una** contrasenya,
    que ha de ser fora del repositori.

## Demo

<div class="demo" data-demo="l07-vault"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l07-vault.txt"
    ```

## Les ordres

| Ordre | Fa |
| --- | --- |
| `ansible-vault create fitxer.yml` | En crea un de nou, ja xifrat |
| `ansible-vault edit fitxer.yml` | L'obre, i el torna a xifrar en desar |
| `ansible-vault view fitxer.yml` | El mostra |
| `ansible-vault encrypt fitxer.yml` | Xifra un que ja existeix |
| `ansible-vault rekey fitxer.yml` | Canvia la contrasenya |

## Un patró que funciona

[![El fitxer xifrat va al repositori i la contrasenya de Vault, a fora](assets/images/vault.svg){ width="800" loading=lazy }](assets/images/vault.svg)

Separa els **noms** dels **valors**:

```yaml title="group_vars/bd/vars.yml (en clar)"
bd_clau: "{{ vault_bd_clau }}"
```

```yaml title="group_vars/bd/vault.yml (xifrat)"
vault_bd_clau: …
```

Així pots buscar on es fa servir `bd_clau` sense desxifrar res.

## On és la contrasenya de Vault?

| Lloc | Què en penso |
| --- | --- |
| Al repositori | **Mai.** És com deixar la clau al pany |
| `--ask-vault-pass` | Bé per a una persona |
| Un fitxer `600` al node de control | El d'aquest laboratori. Acceptable si el node està ben protegit |
| Un gestor de secrets, amb un script | El millor per a un equip: `vault_password_file` pot ser un programa |

!!! warning "Dues contrasenyes alhora"
    Si `ansible.cfg` ja té un `vault_password_file`, `--vault-password-file` **n'afegeix** una altra i les prova totes dues. Per comprovar que un fitxer *no* s'obre amb una
    contrasenya, fes servir la variable `ANSIBLE_VAULT_PASSWORD_FILE`, com a la demo.

!!! danger "🔒 Seguretat: xifrar després no serveix"
    Si el secret ha estat en text en un commit, **continua a l'historial** encara que després el xifris o l'esborris. La solució no és amagar-lo: és
    **canviar-lo**. Al [lab 4](labs/lab4-porpra.md) el recuperaràs d'un repositori «net».

    I Vault només protegeix el fitxer. Un cop desxifrat, el secret pot sortir per la pantalla, pels registres o per la llista de processos
    ([L9](l09-registres.md)).

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `Attempting to decrypt but no vault secrets found` | Falta la contrasenya | `--ask-vault-pass` o `vault_password_file` |
| `Decryption failed` | No és la contrasenya d'aquell fitxer | Pregunta qui el va xifrar |
| Els canvis no es poden comparar a Git | El fitxer sencer canvia cada vegada | Un fitxer de secrets petit per grup |

## Comprova què has après

??? question "Un company que coneixia la contrasenya de Vault marxa de l'empresa. N'hi ha prou amb `rekey`?"
    No. `rekey` protegeix els fitxers a partir d'ara, però ell ja podia llegir els secrets. També s'han de **canviar els secrets**.
