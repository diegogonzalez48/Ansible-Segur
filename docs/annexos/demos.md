# D · Les demos a classe

```bash
cd Ansible-Segur/exemples && ./prepara.sh
python3 demos/demo.py --llista
python3 demos/demo.py l05             # pas a pas: Retorn escriu l'ordre, Retorn l'executa
```

El mode pas a pas va bé per projectar: atura't abans de cada ordre i pregunta «què creieu que sortirà?». S'executa al teu equip, no dins del node de control.

## Com s'escriu una demo

```text
# Text que s'explica
$ ansible all -m ping                    ordre al node de control
$ [web01] systemctl status nginx         ordre com a root en un servidor
> continuació de l'ordre
= ansible-playbook lloc.yml              preparació, que no es veu
? text que ha de sortir                  ! text que NO ha de sortir
```

`python3 demos/demo.py --prova` comprova totes les línies `?` i `!`. Ho fa també el workflow `exemples.yml`, a cada canvi i l'1 de cada mes.

## Tornar a gravar

```bash
python3 demos/demo.py --grava ../docs/demos
```

!!! info "Què és real i què no"
    Les ordres i els resultats són reals, gravats el 19/12/2026 en un servidor de GitHub. El ritme amb què s'escriuen el posa el programa, i les ratlles d'asteriscs
    d'Ansible s'han escurçat.
