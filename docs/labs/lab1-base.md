# Lab 1 · Una base segura per a tothom

!!! abstract "Objectiu"
    Deixar Ubuntu 26.04 i AlmaLinux 10 igual de protegits, amb **un sol rol**, i comprovar-ho des de fora. Temps: 2 h.

## La situació

Els quatre servidors d'`empresa.lab` acaben d'instal·lar-se. SSH admet root amb clau, no hi ha tallafocs i ningú no els actualitza.

## 1 · Mira què hi ha abans

```bash
ansible all -b -m shell -a "sshd -T | grep -E '^(permitrootlogin|passwordauthentication|x11forwarding)'"
ansible all -b -m shell -a "nft list ruleset | head -5"
```

## 2 · Llegeix el rol

| Fitxer | Què fa | Per què |
| --- | --- | --- |
| `ssh.yml` | Només clau, sense root, només els comptes de la llista | Les contrasenyes es proven a milers |
| `tallafocs-*.yml` | Tot tancat menys els ports del grup | El que no es veu no s'ataca |
| `actualitzacions-*.yml` | Seguretat automàtica | Els forats coneguts són els més fàcils |
| `fitxers.yml` | Permisos de `cron` i `sudo`, cap contrasenya buida | Dificulta pujar a root |
| `nucli.yml` | `auditd` i paràmetres del nucli | Només en màquines: un contenidor fa servir el nucli de l'amfitrió |

El fitxer més delicat:

```jinja
--8<-- "exemples/rols/base_segura/templates/sshd.conf.j2"
```

SSH es queda amb el **primer** valor que troba. Per això el fitxer comença per `00-`.

## 3 · Afegeix-te com a administrador

Crea una clau i posa la part pública a `inventari/group_vars/all/administradors.yml`:

```bash
ssh-keygen -t ed25519 -f ~/.claus/anna -C anna
```

```yaml
base_segura_administradors:
  - nom: anna
    clau: "ssh-ed25519 AAAA… anna"
```

## 4 · Primer un, després tots

```bash
ansible-playbook lloc.yml -l web01
ssh -i ~/.claus/anna -o UserKnownHostsFile=~/.claus/known_hosts anna@web01 sudo id
ansible-playbook lloc.yml
ansible-playbook lloc.yml          # ha de dir changed=0
```

## 5 · Comprova-ho des de fora

```bash
ansible-playbook playbooks/comprova.yml
```

```yaml
--8<-- "exemples/playbooks/comprova.yml"
```

## Dues trampes que hem trobat fent el rol

!!! warning "Reiniciar `nftables` esborra les regles de tothom"
    `systemctl restart nftables` buida **totes** les taules, també les de Docker. A la primera versió del rol, els servidors es van quedar sense DNS. La solució és
    `reloaded`, i un fitxer que només toca la seva pròpia taula.

!!! warning "`firewalld` ve amb ports oberts"
    La zona `public` d'AlmaLinux deixa entrar `cockpit` i `dhcpv6-client`. El rol els treu.

## Entrega

1. La sortida de la segona execució, amb `changed=0`.
2. El resultat de `comprova.yml`.
3. Un canvi teu al rol, per exemple un altre paràmetre de SSH, amb la comprovació corresponent.

??? question "Per què el rol no canvia el port 22?"
    Perquè no atura qui busca de debò i complica la feina de tothom. Protegeix molt més permetre només clau i obrir el 22 només des del node de control.

??? success "Ampliació: el 22, només des del node de control"
    A `nftables.conf.j2`, una regla per a SSH amb `ip saddr`:

    ```text
    ip saddr {{ base_segura_control }} tcp dport 22 accept
    ```

    Treu el 22 de la llista general i prova-ho **en un sol servidor**, amb la consola oberta.
