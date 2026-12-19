# Lab 3 · Un compte compromès

!!! abstract "Objectiu"
    Respondre a un incident a tots els servidors alhora: **primer les proves**, després tallar l'accés, i al final canviar les claus sense quedar-te fora. Temps: 2 h.

## La situació

Han robat el portàtil d'en Joan, amb la seva clau SSH. Algú l'ha fet servir a tots els servidors.

```bash
ssh-keygen -q -t ed25519 -N "" -f /tmp/atacant         # fa d'atacant
ansible-playbook lab3-incident/prepara.yml
ssh -F none -i /tmp/atacant -o UserKnownHostsFile=~/.claus/known_hosts joan@web01 sudo id
```

## 1 · Pensa l'ordre

Què faries primer: esborrar el compte, desar-ne els fitxers, matar els processos o bloquejar l'accés?

??? success "L'ordre del laboratori"
    1. **Recollir** l'estat: processos, sessions, registres, fitxers i claus.
    2. **Tallar**: permisos, tasques, claus, compte bloquejat i sessions tancades.
    3. **Revisar** les proves amb calma, al node de control.
    4. **Canviar** les altres claus que hagi pogut veure.

    Esborrar el compte és l'últim, i potser mai: sense el compte, els fitxers queden amb un número i costa saber de qui eren.

## 2 · Respon

```bash
ansible-playbook lab3-incident/resposta.yml -e compte=joan
```

```yaml
--8<-- "exemples/lab3-incident/resposta.yml"
```

Fixa't en el primer control: el nom del compte ha de complir un patró, i no pot ser `root` ni el d'Ansible. Amb presses, `-e compte=ansible` et deixaria fora de tot arreu.

## 3 · Llegeix les proves

```bash
cd informes/incident-joan
sha256sum -c web01/empremtes.txt 2>/dev/null || (cd web01 && sha256sum -c empremtes.txt)
less web01/estat.txt
tar -tzf web01/fitxers.tgz
```

1. Des d'on va entrar, i quan?
2. Què va deixar per tornar a entrar?
3. A quins servidors?

## 4 · Canvia la clau d'Ansible

Si l'atacant va ser root, potser ha vist altres claus. Canviar la d'Ansible té un perill: quedar-te fora.

```yaml
--8<-- "exemples/lab3-incident/rota-clau.yml"
```

La vella no s'esborra fins que la nova ha funcionat **a tots**. Si falla en un, `any_errors_fatal` ho atura tot amb la clau vella encara bona.

## 5 · Comprova-ho

Al teu equip, tota la seqüència, d'atacant a comprovació:

```bash
lab3-incident/prova.sh
```

Ha de dir que l'atacant entrava a 4 de 4 servidors i que ara entra a 0 de 4.

!!! danger "🔒 Seguretat: el que aquest playbook no fa"
    Si l'atacant ha estat **root**, pot haver canviat qualsevol cosa, fins i tot les eines amb què busques. Aquest playbook talla l'accés i desa proves, però en un cas
    real el servidor **es torna a fer de nou** des de `lloc.yml`. També cal avisar qui toqui i, si hi ha dades personals, mirar els terminis legals.

## Entrega

Un informe d'una pàgina: cronologia amb hores, què va fer l'atacant, què has fet tu i tres mesures perquè no torni a passar.
