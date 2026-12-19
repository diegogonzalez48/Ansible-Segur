# E · Ús als mòduls

| Mòdul | Què se'n fa servir |
| --- | --- |
| **0374** Administració de sistemes operatius, A7 (automatització) | L0 a L6, lab 2 |
| **0374**, A8 (guions) | L2 i L5, en comparació amb Bash i PowerShell |
| **C037** Seguretat en sistemes, xarxes i serveis | L7 a L10, labs 1 i 4, A1 |
| **C038** Ciberseguretat i hacking ètic | Lab 4 (part vermella), lab 3 (proves per a la forense) |
| **0378** Seguretat i alta disponibilitat | Lab 1 com a exemple de tallafocs i comptes |
| **0379** Projecte intermodular | `lloc.yml` com a documentació que es pot executar |

## Curs curt, de 6 hores

L0, L1, L2, L6, L7 i el [lab 4](../labs/lab4-porpra.md).

## Amb els altres cursos

| Tens | Com s'hi connecta |
| --- | --- |
| [Vagrant segur](https://diegogonzalez48.github.io/Vagrant-Segur/) i [Incus segur](https://diegogonzalez48.github.io/Incus-Segur/) | Fan les màquines; Ansible les deixa a punt |
| [Bash segur](https://diegogonzalez48.github.io/Bash-Segur/) | El que Ansible no fa bé: una feina petita en un sol equip |
| [PowerShell segur](https://diegogonzalez48.github.io/PowerShell-Segur/) | El codi de dins de `win_powershell` |
| [SQL segur](https://diegogonzalez48.github.io/SQL-Segur/) | Els servidors `bd`, amb un motor de debò |
| [Docker CE segur](https://diegogonzalez48.github.io/Docker-CE-Segur/) | Per entendre el laboratori |

## Idees per avaluar

| Què | Com |
| --- | --- |
| Idempotència | La segona execució davant del docent |
| Entén el que fa | Li canvies un fitxer i ha de dir què sortirà a `--check` abans d'executar-lo |
| Secrets | `ataca.sh` contra el seu projecte |
| Resposta a incidents | L'informe del lab 3 |
