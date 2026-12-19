# Lab 2 · Algú ha tocat alguna cosa

!!! abstract "Objectiu"
    Trobar els canvis fets a mà, saber què és, arreglar-ho i programar la revisió cada nit. Temps: 2 h.

## La situació

Divendres a la tarda, quatre persones van fer «un canviet» cadascuna. Ningú no ho va apuntar.

## Demo

<div class="demo" data-demo="lab2-deriva"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/lab2-deriva.txt"
    ```

## 1 · Fes el mal

Al teu equip, fora del node de control, i sense mirar el guió:

```bash
lab2-deriva/toca.sh
```

## 2 · Busca-ho

```bash
ansible-playbook lloc.yml --check --diff
```

Troba els canvis en coses que **el rol gestiona**. Però n'hi falten. Per què?

??? question "Per què `--check` no ho veu tot?"
    Ansible només mira el que diu el playbook. Si el rol no parla de `cron`, una tasca nova a `/etc/cron.d` li és igual. **El que sobra no es veu si no ho busques.**

## 3 · Busca el que sobra

```yaml
--8<-- "exemples/lab2-deriva/auditoria.yml"
```

| Mira | Perquè un atacant… |
| --- | --- |
| Comptes amb UID 0 o amb consola que no són a la llista | …es fa un segon root |
| Fitxers de `cron` que no són de cap paquet | …torna a entrar cada cinc minuts |
| Claus SSH de root | …entra sense contrasenya |

## 4 · Tot junt

```bash
lab2-deriva/revisio.sh
```

Fa les dues coses, escriu un informe a `informes/` i acaba amb codi 1 si hi ha res. No canvia cap servidor.

## 5 · Decideix i arregla

Abans d'executar res, pregunta't per cada troballa: **és un error, un canvi legítim que ningú no va apuntar o un atac?**

| És | Què fas |
| --- | --- |
| Un error | `ansible-playbook lloc.yml` |
| Un canvi legítim | El poses al rol o a l'inventari. Si no, demà desapareixerà |
| Un atac | **Atura't.** Primer les proves: [lab 3](lab3-incident.md) |

## 6 · Cada nit

```bash
crontab -e
# 15 6 * * *  cd /ruta/Ansible-Segur/exemples && docker compose exec -T control lab2-deriva/revisio.sh
```

Amb l'[annex de Telegram](../annexos/telegram.md), el resum t'arriba al mòbil.

!!! danger "🔒 Seguretat: detectar i arreglar no són el mateix"
    Executar `lloc.yml` cada nit sense mirar-ho sembla còmode, però **esborra les proves**. Que la revisió automàtica només miri, i que arregli una persona.

## Entrega

Una taula amb els quatre canvis: servidor, què era, com l'has trobat, quin risc tenia i què has fet. I una comprovació nova a `auditoria.yml`, per exemple fitxers amb
`setuid` que no siguin de cap paquet.
