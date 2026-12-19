# L8 · Claus, sudo i mínim privilegi

!!! abstract "En 1 minut"
    El compte d'Ansible pot fer-ho tot a tots els servidors. Cal protegir **com hi entra**, **què pot fer** i **amb qui parla**.

## Demo

<div class="demo" data-demo="l08-acces"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l08-acces.txt"
    ```

## Amb qui parla: les claus dels servidors

La primera vegada que entres en un servidor, SSH pregunta si la seva clau és bona. Amb `host_key_checking = False`, Ansible **diu que sí a tot**, i un impostor rebria els
teus secrets. En trobaràs a centenars de tutorials.

El laboratori ho fa bé: `prepara.sh` llegeix la clau **des de dins** de cada servidor, no per la xarxa. Amb servidors de debò:

| Situació | D'on treus la clau |
| --- | --- |
| Màquina virtual | De la consola de Proxmox: `cat /etc/ssh/ssh_host_ed25519_key.pub` |
| Servidor nou amb cloud-init | Li dones tu la clau en crear-lo |
| Molts servidors | Una autoritat de certificació de SSH |

`ssh-keyscan` no comprova res: només copia el que li respon la xarxa.

## Com hi entra: la clau d'Ansible

- Un compte **només per a Ansible**, no el d'una persona. Als registres es veu què ha fet cadascú.
- Clau `ed25519`, amb permisos `600`, al node de control i enlloc més.
- Amb contrasenya i `ssh-agent` quan l'executa una persona.
- Es canvia quan algú amb accés marxa. El [lab 3](labs/lab3-incident.md) ho fa sense quedar-se fora.

## Què pot fer: `sudo`

Ansible necessita `sudo` per a **qualsevol** ordre. Els mòduls són programes de Python que canvien cada vegada, i no es pot fer una llista d'ordres
permeses. Per tant:

| No serveix | Serveix |
| --- | --- |
| Limitar les ordres del compte `ansible` | Protegir la clau i el node de control |
| Compartir aquest compte amb tothom | Un compte petit per a cada tasca petita |
| | `from="10.10.10.5"` a `authorized_keys`: la clau només val des del node de control |

`from=` és una línia i atura qui es copiï la clau:

```yaml
- ansible.posix.authorized_key:
    user: ansible
    key: "{{ lookup('file', '~/.claus/id_ansible.pub') }}"
    key_options: 'from="10.10.10.5"'
```

!!! danger "🔒 Seguretat: qui té el node de control ho té tot"
    És el servidor més important de l'empresa. Que no faci res més, sense serveis oberts, amb pocs comptes, actualitzat i amb còpies de seguretat xifrades.

## Errors típics

| Símptoma | Causa | Solució |
| --- | --- | --- |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | Han reinstal·lat el servidor, o algú s'hi fa passar | **Esbrina quina de les dues** abans d'esborrar res |
| `Permission denied (publickey)` | La clau no és al servidor, o `AllowUsers` no inclou el compte | Mira `sshd -T` i els permisos de `~/.ssh` |
| M'he quedat fora després de configurar SSH | `AllowUsers` sense el compte d'Ansible | La consola de la màquina. I, la pròxima vegada, un servidor primer |

## Comprova què has après

??? question "Per què `host_key_checking = False` és perillós si la connexió va xifrada igualment?"
    Perquè el xifratge només garanteix que ningú escolta pel mig. No garanteix **qui hi ha a l'altra punta**.
