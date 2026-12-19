# Ansible segur

Aprèn **Ansible** de zero fins a deixar tots els servidors d'una empresa segurs amb una sola ordre, i a **demostrar que ho continuen sent**. Tot s'ha executat de debò a
**Ubuntu 26.04 LTS**, **AlmaLinux 10** i **Windows Server 2025**. CFGS ASIX, perfil professional en ciberseguretat. Curs 2026-27.

!!! abstract "En 1 minut"
    Configurar un servidor a mà és fàcil. Configurar-ne deu iguals, i que d'aquí a sis mesos encara ho siguin, no. Amb Ansible escrius **com han d'estar** i ell se
    n'encarrega. Però el node que ho fa té les claus de tots: si el perds, ho perds tot. Aquí aprendràs les dues coses.

## Així comença: algú ha tocat alguna cosa

<div class="demo" data-demo="lab2-deriva"></div>

??? example "La demo en text"
    ```text
    --8<-- "docs/demos/lab2-deriva.txt"
    ```

## Com funciona cada lliçó

| Bloc | Per a què serveix |
| --- | --- |
| **En 1 minut** | La idea principal |
| **Demo** ▶ | Les ordres gravades. Es pot aturar i copiar el text |
| **🔒 Seguretat** | El que un atacant aprofitaria i com evitar-ho |
| **Errors típics** | Els problemes que es troba tothom |
| **Comprova què has après** i **Repte** | Preguntes i exercicis amb la solució amagada |

## Ruta d'aprenentatge

| Bloc | Lliçó | Aprendràs a… | Temps |
| --- | --- | --- | --- |
| 1 · Començar | [L0 · El laboratori](l00-que-es.md) | Engegar un node de control i quatre servidors | 30 min |
| | [L1 · Inventari](l01-inventari.md) | Preguntar a tots els servidors alhora | 30 min |
| | [L2 · Primer playbook](l02-primer.md) | Escriure el resultat, i no les passes | 45 min |
| 2 · Escriure'n de bons | [L3 · Variables](l03-variables.md) | Un playbook per a sistemes diferents | 45 min |
| | [L4 · Plantilles](l04-plantilles.md) | Configurar serveis i recarregar-los només si cal | 45 min |
| | [L5 · Errors](l05-errors.md) | Desfer un canvi dolent abans que caigui tot | 45 min |
| | [L6 · Rols](l06-rols.md) | Ordenar-ho i tornar-ho a fer servir | 45 min |
| 3 · Ciberseguretat | [L7 · Vault](l07-vault.md) | Guardar secrets al repositori sense regalar-los | 45 min |
| | [L8 · Claus i privilegis](l08-acces.md) | Saber amb qui parles i amb quins permisos | 45 min |
| | [L9 · Què queda escrit](l09-registres.md) | Tancar les quatre fuites d'un secret | 30 min |
| | [L10 · Cadena](l10-cadena.md) | No executar codi de desconeguts com a root | 30 min |
| 4 · Laboratoris | [Labs 1 a 4](labs/lab1-base.md) | Base segura, deriva, incident i porpra | 8 h |
| 5 · Ampliació | [A1 a A3](ampliacio/a1-windows.md) | Windows, proves automàtiques i Git | 4 h |

Unes **16 hores** de curs i **4 més** d'ampliació. Curs curt, de 6 hores: L0, L1, L2, L6, L7 i el [lab 4](labs/lab4-porpra.md).

I un extra: [que el resum de cada nit t'arribi per Telegram](annexos/telegram.md).

## Què necessites

- Docker 28 o posterior i Python 3, en un Linux, una VM o WSL 2. Amb un equip de **8 GB** n'hi ha prou: els cinc contenidors junts ocupen uns 250 MB en repòs.
- Saber moure't per una terminal i haver fet servir SSH.

## Versions de referència (desembre de 2026)

| Component | Versió | Suport |
| --- | --- | --- |
| **ansible-core** | 2.22 | Fins al maig de 2028. Ansible no té cap versió LTS |
| Node de control | Ubuntu 26.04 LTS | Fins al maig de 2031 |
| Servidors | Ubuntu 26.04 LTS, AlmaLinux 10, Windows Server 2025 | |

El paquet `ansible-core` d'Ubuntu 26.04 és el 2.20, amb suport fins al maig de 2027. Per això el curs l'instal·la a part.

!!! note "Llicència i autoria"
    Material docent de Diego González (curs 2026-27), amb llicència
    [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.ca). El reproductor de les demos és
    [asciinema-player](https://github.com/asciinema/asciinema-player) (Apache 2.0).
