# A · Full de referència

## Ordres

| Vull | Ordre |
| --- | --- |
| Responen? | `ansible all -m ping` |
| Veure l'inventari | `ansible-inventory --graph` |
| Variables d'un servidor | `ansible-inventory --host web01` |
| Mirar sense tocar | `ansible-playbook lloc.yml --check --diff` |
| Un sol servidor | `-l web01` |
| Només una part | `--tags ssh`, `--skip-tags ssh` |
| Començar a mitges | `--start-at-task "Configura SSH"` |
| Pas a pas | `--step` |
| Veure què passa | `-v`, `-vvv` (compte amb els secrets) |
| Documentació d'un mòdul | `ansible-doc ansible.builtin.template` |
| Editar un secret | `ansible-vault edit fitxer.yml` |

## Mòduls de cada dia

| Per a | Mòdul |
| --- | --- |
| Paquets | `package`, `apt`, `dnf` |
| Serveis | `service`, `systemd_service` |
| Fitxers | `copy`, `template`, `file`, `lineinfile`, `fetch` |
| Comptes i claus | `user`, `group`, `ansible.posix.authorized_key` |
| Tallafocs | `ansible.posix.firewalld`, o una plantilla de nftables |
| Comprovar | `assert`, `uri`, `wait_for`, `stat` |
| Baixar | `get_url`, sempre amb `checksum` |
| Si no hi ha res més | `command`, i només després `shell` |

## Una tasca ben feta

```yaml
- name: Configura el servei                # un verb i què
  ansible.builtin.template:                # el nom complet del mòdul
    src: app.conf.j2
    dest: /etc/app.conf
    owner: root
    mode: "0600"                           # sempre, i entre cometes
    validate: app --check %s               # si l'eina ho permet
  notify: Recarrega app
  no_log: true                             # si porta secrets
  diff: false
```

## Abans d'executar en un servidor de debò

- [ ] `ansible-lint` sense errors.
- [ ] `--check --diff`, llegit de dalt a baix.
- [ ] Un servidor primer, amb `-l`.
- [ ] Tinc la consola de la màquina a mà, per si SSH deixa d'anar.
- [ ] Sé com desfer-ho.
- [ ] La segona execució diu `changed=0`.
