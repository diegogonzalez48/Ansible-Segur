# Lab 4 · Porpra: robar els secrets i tapar els forats

!!! abstract "Objectiu"
    Treure la contrasenya de la base de dades d'un projecte d'Ansible mal fet, de **set maneres**, i després refer-lo perquè cap no funcioni. Temps: 2–3 h.

!!! danger "Només al laboratori"
    `lab4-porpra/vulnerable/` és **insegur a propòsit**. Fes-ho només amb els contenidors d'aquest curs i amb el compromís ètic signat.

## Part vermella

El projecte desplega una aplicació als servidors `bd`:

```yaml
--8<-- "exemples/lab4-porpra/vulnerable/desplega.yml"
```

```ini
--8<-- "exemples/lab4-porpra/vulnerable/ansible.cfg"
```

Abans de continuar, **llegeix-ho i apunta tots els problemes que hi vegis**. N'hi ha set.

| # | Intent | Pista |
| --- | --- | --- |
| 1 | L'historial de Git | Algú va esborrar el fitxer «perquè no es veiés». `git log -p` |
| 2 | La llista de processos | Entra com a usuari sense permisos i mira `ps -eo args` mentre es desplega |
| 3 | El fitxer de configuració | Qui pot llegir `/etc/intranet.env`? |
| 4 | La pantalla | Què ensenya `diff`? |
| 5 | El registre | On escriu `log_path`, i què? |
| 6 | El full d'altes | Un alumne es diu `Mala $(touch /root/pwned)` |
| 7 | L'impostor | La clau d'un servidor ha canviat. Ansible se n'adona? |

Quan ho hagis provat a mà, al teu equip:

```bash
lab4-porpra/ataca.sh vulnerable
```

```text
== 7 de 7 atacs funcionen contra «vulnerable»
```

## Part blava

Refés el projecte a `lab4-porpra/meu/`. L'objectiu és que `ataca.sh` digui **0 de 7** i que l'aplicació continuï desplegant-se.

??? success "Una solució"
    ```yaml
    --8<-- "exemples/lab4-porpra/segur/desplega.yml"
    ```

    ```ini
    --8<-- "exemples/lab4-porpra/segur/ansible.cfg"
    ```

| # | Com es tapa | Lliçó |
| --- | --- | --- |
| 1 | Secrets amb Vault des del primer commit. I el que ja ha sortit, **es canvia** | [L7](../l07-vault.md) |
| 2 | El secret va per `stdin`, no a la línia d'ordres | [L9](../l09-registres.md) |
| 3 | `mode: "0600"` i propietari | [L9](../l09-registres.md) |
| 4 | `diff: false` | [L9](../l09-registres.md) |
| 5 | `no_log: true` | [L9](../l09-registres.md) |
| 6 | Un mòdul en lloc de `shell` | [L3](../l03-variables.md) |
| 7 | `host_key_checking = True` i claus conegudes | [L8](../l08-acces.md) |

```bash
lab4-porpra/ataca.sh segur
```

??? question "L'atac 6 només escriu un nom en un fitxer. Per què és el més greu?"
    Perquè és l'únic que **executa** ordres, i ho fa com a root. Els altres roben un secret; aquest es queda el servidor. I l'atacant ni tan sols necessita cap
    compte: n'hi ha prou que algú li accepti un formulari.

## Entrega

1. El teu projecte, amb la sortida d'`ataca.sh`.
2. Per a cada forat: què es podia fer, com ho has tapat i com ho has comprovat.
3. Un **vuitè** atac que se t'acudeixi, encara que no te'n surtis.
