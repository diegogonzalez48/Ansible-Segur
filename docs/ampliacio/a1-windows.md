# A1 · Windows Server 2025

!!! abstract "En 1 minut"
    Ansible també gestiona Windows. El node de control continua sent Linux; al servidor hi ha d'haver SSH i PowerShell, i els mòduls són uns altres: comencen per
    `win_`.

## Preparar el servidor

Al Windows Server, com a administrador, amb la clau pública d'Ansible:

```powershell
--8<-- "exemples/windows/prepara-ssh.ps1"
```

La clau dels administradors no va a la seva carpeta, sinó a `C:\ProgramData\ssh\administrators_authorized_keys`, i només l'han de poder tocar `SYSTEM` i els
administradors. Si no, SSH la ignora sense dir res. És l'error més habitual.

Apunta la clau del servidor **des del mateix servidor** i posa-la a `~/.claus/known_hosts` del node de control:

```powershell
Get-Content C:\ProgramData\ssh\ssh_host_ed25519_key.pub
```

## L'inventari

```yaml
--8<-- "exemples/windows/inventari.yml"
```

```bash
ansible -i windows/inventari.yml windows -m ansible.windows.win_ping
ansible-playbook -i windows/inventari.yml windows/windows.yml
```

## El playbook

```yaml
--8<-- "exemples/windows/windows.yml"
```

Quan no hi ha cap mòdul per a una cosa, `win_powershell` executa un bloc i tu dius si ha canviat amb `$Ansible.Changed`. Així continua sent idempotent.

## SSH, WinRM o PSRP?

| Connexió | Quan |
| --- | --- |
| **SSH amb clau** | Servidors nous i fora de domini. La d'aquí |
| **PSRP o WinRM amb Kerberos** | Servidors de domini: fa servir els comptes d'Active Directory |
| WinRM amb `basic` i sense xifrar | Mai, encara que surti a molts tutorials |

!!! danger "🔒 Seguretat: el compte d'administrador del domini, no"
    Si Ansible entra a tots els Windows com a administrador del domini, qui prengui el node de control té **tota l'empresa**. Un compte local diferent per a cada servidor
    (amb LAPS) o un de domini que només sigui administrador dels servidors que toca.

## Comprova què has après

??? question "`win_ping` funciona, però un mòdul normal com `copy` dona un error de Python. Què passa?"
    Els mòduls normals són de Python, i Windows no en porta. Fes servir els de Windows: `ansible.windows.win_copy`.
