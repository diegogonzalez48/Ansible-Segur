"""Genera els dibuixos del web.

    python3 eines/dibuixos/genera.py    ->  docs/assets/images/*.svg

Els SVG es desen al repositori: el web no carrega cap script ni cap CDN.
Per canviar un dibuix, edita aquest fitxer i torna'l a executar; no retoquis
els SVG a mà. L'estil (estil.py) és el mateix a tots els mòduls.
"""
from estil import *


def peces():
    d = Dibuix("ansible-peces", 420, "Tu dius com ha d'estar, ell mira què falta",
        "El node de control té l'inventari, el playbook i la clau SSH. Entra a cada servidor per SSH, hi executa els mòduls amb Python i torna ok o changed. No hi ha cap agent.")
    d.zona(28, 62, 300, 226, "Node de control", "t")
    for y, t, s, c in ((104, "inventari", "quins servidors", "b"), (162, "playbook", "com han d'estar", "l"), (220, "clau SSH i Vault", "per entrar-hi", "o")): d.caixa(48, y, 260, 48, FONS, C[c][0], 8, 1.7); d.text(62, y + 30, t, 15, C[c][0], "start", 700); d.text(294, y + 30, s, 13, SUAU, "end")
    for y, n, r, c in ((104, "ubu01", "ok", "t"), (175, "alma01", "changed", "o"), (246, "web01", "ok", "t")): d.linia([(332, 175 + (y - 175) * .4), (536, y)], TINTA, 2.6, fletxa=True); d.servidor(570, y, TINTA); d.text(606, y + 5, n, 15, anc="start", pes=700); d.etiqueta(718, y, r, C[c][0], C[c][1], 14, True, w=92)
    d.etiqueta(430, 175, "SSH", TINTA, FONS, 14)
    d.nota(304, "Cap agent: n'hi ha prou amb SSH i Python. La segona vegada, tot ha de sortir «ok»: és la idempotència.", "El node de control té les claus de tot: és l'equip que més s'ha de protegir.", "Si la segona passada torna a dir «changed», hi ha una tasca mal escrita.")
    return d


def secrets():
    d = Dibuix("vault", 400, "Què va a Git i què no",
        "El playbook i el fitxer xifrat amb Vault poden anar a Git. La contrasenya de Vault ve d'un gestor de contrasenyes i no s'escriu mai al repositori. La tasca que fa servir el secret porta no_log.")
    d.zona(28, 62, 430, 190, "Dins del repositori", "t"); d.zona(482, 62, 290, 190, "Fora, sempre", "v")
    for y, t, s in ((96, "playbook.yml", "es pot llegir"), (146, "vars.yml", "clau_bd: \"{{ vault_clau_bd }}\""), (196, "vault.yml", "$ANSIBLE_VAULT;1.1;AES256")): d.caixa(46, y, 394, 42, FONS, TEAL, 7, 1.6); d.text(60, y + 26, t, 14, TEAL, "start", 700, True); d.text(426, y + 26, s, 13, SUAU, "end", mono=True)
    d.clau(530, 126, VERMELL); d.text(562, 124, "la contrasenya", 15, VERMELL, "start", 700); d.text(562, 143, "de Vault", 15, VERMELL, "start", 700); d.text(500, 184, "en un gestor de contrasenyes,", 14, anc="start"); d.text(500, 204, "que un guió llegeix quan cal", 14, anc="start")
    d.linia([(530, 218), (530, 234), (464, 234), (464, 218), (444, 218)], VERMELL, 2.6, fletxa=True); d.text(620, 236, "obre vault.yml", 13, VERMELL, pes=600)
    d.caixa(28, 268, 744, 38, TARONJA_C, TARONJA, 8, 1.6); d.text(44, 292, "no_log: true", 15, TARONJA, "start", 700, True); d.text(176, 292, "a les tasques que fan servir el secret: si no, surt a la pantalla i al registre", 14, anc="start")
    d.nota(322, "Vault protegeix el fitxer. Un cop obert, el secret arriba al servidor com qualsevol altre.", "Si la contrasenya de Vault s'ha pujat a Git, es canvien tots els secrets, no només ella.")
    return d


desa(peces, secrets)
