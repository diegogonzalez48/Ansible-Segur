# C · Avisar per Telegram

!!! abstract "En 1 minut"
    Al final de la [revisió de cada nit](../labs/lab2-deriva.md), un bot t'envia un resum de tres línies. El bot **només avisa**: no rep ordres i no porta cap detall.

```text
⚠️ Revisió de 4 servidors
3 bé · 1 amb troballes · 0 no responen
Detalls: informe al node de control
```

## Les regles

| Regla | Per què |
| --- | --- |
| El bot només envia | Si algú el roba, no pot tocar cap servidor |
| El token, a Vault | Qui el té es pot fer passar pel bot |
| Només recomptes | Telegram és un servei extern, i els missatges dels bots no van xifrats d'extrem a extrem. Res de noms, IP ni errors |
| Només surt a internet el node de control | Els servidors no necessiten cap permís nou |
| Si Telegram falla, la revisió continua | Un avís no pot aturar la feina |

## Posar-ho en marxa

**1 · Crea el bot.** A Telegram, parla amb **@BotFather**, escriu `/newbot` i desa el token. Amb `/setjoingroups` impedeix que l'afegeixin a altres grups.

**2 · Troba el número del teu xat.** Envia un missatge al bot i, al node de control, escriu el token sense que es vegi ni quedi a l'historial:

```bash
read -rs T
curl -s --config - <<<"url = \"https://api.telegram.org/bot$T/getUpdates\"" | python3 -m json.tool | grep -A1 '"chat"'
unset T
```

El número és l'`id`. El token va per l'entrada de `curl` perquè a la línia d'ordres es veuria a la llista de processos.

**3 · Desa'ls xifrats:**

```bash
cp telegram/secret.yml.exemple telegram/secret.yml
nano telegram/secret.yml
ansible-vault encrypt telegram/secret.yml
```

**4 · Prova-ho:**

```bash
ansible-playbook telegram/avisa.yml -e '{"total": 4, "be": 4, "amb_troballes": 0, "troballes": 0, "no_respon": 0}'
```

A partir d'aquí, `lab2-deriva/revisio.sh` avisa sol, perquè troba el fitxer `secret.yml`.

**5 · El tallafocs.** El node de control ha de poder sortir cap a `api.telegram.org` pel port 443, i a res més que no necessiti.

## El playbook

```yaml
--8<-- "exemples/telegram/avisa.yml"
```

!!! danger "🔒 Per què `no_log` és imprescindible aquí"
    El mòdul `community.general.telegram` 14.1.0 marca el token com a secret, i Ansible l'hauria d'amagar. Però **quan l'enviament falla** escriu l'adreça sencera, i el token hi surt amb
    els dos punts canviats per `%3A`. Ansible no el reconeix i el mostra:

    ```text
    Failed to send message, return status = 401
    url = https://…/bot123456%3ADOLENT-de-prova/SendMessage
    ```

    Comprovat el 19/12/2026 amb un token inventat i un servidor de mentida (`proves/prova-telegram.sh`). Amb `no_log: true` no surt ni amb `-vvv`.

## Si el token s'ha escapat

1. A **@BotFather**, `/revoke` i tria el bot. El token vell deixa de funcionar a l'instant.
2. `ansible-vault edit telegram/secret.yml` i posa-hi el nou.
3. Busca per on ha sortit: historial de Git, registres, captures de pantalla.

No cal esborrar el bot ni avisar Telegram.

## Què no s'ha provat

L'enviament a Telegram **de debò**: les proves fan servir un servidor que respon igual, sense sortir a internet. El primer missatge real serà el teu.
