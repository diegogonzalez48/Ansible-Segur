# A3 · Des de Git, amb revisió

!!! abstract "En 1 minut"
    Si tot canvi passa per un repositori, queda qui l'ha fet, qui l'ha revisat i com es desfà. El pas següent és que Git comprovi el codi sol, i que **una persona**
    decideixi quan s'aplica.

## El camí d'un canvi

1. Una branca i una *pull request*.
2. Comprovació automàtica: `ansible-lint` i Molecule.
3. `--check --diff` contra els servidors, i el resultat a la revisió.
4. Una altra persona ho aprova.
5. S'aplica: primer un servidor, després la resta.

## Comprovar a cada canvi

El workflow d'aquest mateix curs fa el pas 2 sense necessitar cap secret ni cap accés als servidors:

```yaml
--8<-- ".github/workflows/exemples.yml"
```

## Qui aplica: empènyer o estirar

| | Empènyer (*push*) | Estirar (*pull*) |
| --- | --- | --- |
| **Com** | El node de control entra als servidors | Cada servidor baixa el repositori i s'aplica el playbook |
| **Ordre** | `ansible-playbook` | `ansible-pull` |
| **Bo per a** | Pocs servidors, control | Molts, o portàtils que no sempre hi són |
| **Risc** | El node de control ho pot tot | Qui controli el repositori ho pot tot |

```bash
ansible-pull -U https://git.empresa.lab/infra.git --verify-commit -i "$(hostname)," lloc.yml
```

`--verify-commit` només accepta commits **signats** amb una clau GPG que el servidor conegui. Sense això, qui entri al repositori és root a tot arreu.

!!! danger "🔒 Seguretat: no donis la clau d'Ansible a GitHub"
    Posar la clau SSH i la contrasenya de Vault com a secrets de GitHub Actions vol dir que qualsevol que pugui canviar un workflow pot entrar a tots els servidors. Si vols
    aplicar automàticament, fes servir un *runner* propi dins de la xarxa, només per a la branca principal, i amb aprovació manual.

## Comprova què has après

??? question "Algú proposa aplicar `lloc.yml` sol cada vegada que es fusiona una PR. Què li diries?"
    Que primer n'hi ha prou que es **comprovi** sol. Per aplicar-ho sol calen bones proves, `serial`, marxa enrere i algú que rebi l'avís si falla.
