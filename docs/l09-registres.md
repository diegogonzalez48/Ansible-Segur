# L9 · Què queda escrit

!!! abstract "En 1 minut"
    Un secret pot estar ben xifrat a Vault i sortir després per la pantalla, pel registre d'Ansible, per la llista de processos o per un fitxer que pot llegir
    tothom. Cal tancar **les quatre** sortides.

## Demo

<div class="demo" data-demo="l09-registres"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/l09-registres.txt"
    ```

## Les quatre fuites

| Per on surt | Malament | Bé |
| --- | --- | --- |
| **Pantalla** | `--diff` ensenya el fitxer sencer | `diff: false` i `no_log: true` a la tasca |
| **Registre** | `log_path` ho desa tot | `no_log: true`, i el registre amb permisos `600` |
| **Processos** | `shell: ordre --clau {{ clau }}` | `stdin: "{{ clau }}"`, o un fitxer de permisos `600` |
| **Fitxer** | `mode: "0644"` | `mode: "0600"` i el propietari correcte |

## `no_log`

```yaml
--8<-- "exemples/playbooks/l09-registres.yml"
```

Amb `no_log`, si la tasca falla tampoc no veuràs per què. Durant el desenvolupament, prova-la amb un secret **inventat** i sense `no_log`, i posa'l abans de fer servir
el de debò.

Alguns mòduls ja amaguen sols els paràmetres que són contrasenyes, però **no te'n refiïs**. El mòdul de Telegram ho fa, i tot i així escriu el token quan
falla: ho hem comprovat a l'[annex C](annexos/telegram.md).

## On mirar

```bash
grep -rn "shell:\|command:" --include='*.yml' .       # hi ha algun secret a la línia?
ansible-lint                                          # la regla no-log-password avisa d'alguns casos
```

!!! danger "🔒 Seguretat: les eines de CI ho guarden tot"
    Si executes Ansible des de GitHub Actions o GitLab, la sortida es desa durant setmanes i la pot llegir tot l'equip. Una sola tasca sense `no_log` hi deixa el secret.

## Comprova què has après

??? question "La tasca té `no_log: true`, però la contrasenya surt a `ps aux` del servidor. Com pot ser?"
    `no_log` amaga el que escriu **Ansible**. El que es veu al servidor depèn de com es passa el secret al programa. Cal fer-ho per l'entrada estàndard o amb un
    fitxer protegit.
