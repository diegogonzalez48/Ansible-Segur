#!/usr/bin/env python3
"""Reprodueix, comprova i grava les demos del curs (només biblioteca estàndard). Cal haver executat ../prepara.sh.

  python3 demo.py l03              pas a pas: Retorn escriu l'ordre, Retorn l'executa
  python3 demo.py --llista         quines n'hi ha
  python3 demo.py --prova          comprova els resultats de totes
  python3 demo.py --grava CARPETA  en desa la gravació i el text

Format dels fitxers .demo: una línia, un prefix.
  # text     explicació                      $ ordre          s'executa al node de control, a /curs
  > text     continuació de l'ordre          $ [web01] ordre  s'executa com a root en aquell servidor
  ? text     ha de sortir al resultat        ! text           NO ha de sortir
  = ordre    preparació: s'executa al node de control sense ensenyar-la (també «= [web01] ordre»)
"""
import argparse
import json
import pathlib
import re
import subprocess
import sys

AQUI = pathlib.Path(__file__).resolve().parent
COMPOSE = ["docker", "compose", "-f", str(AQUI.parent / "compose.yaml"), "exec", "-T"]
ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")


def executa(lloc, ordre, color):
    entorn = ["-e", "ANSIBLE_FORCE_COLOR=1"] if color and lloc == "control" else ["-e", "ANSIBLE_NOCOLOR=1"]
    r = subprocess.run(COMPOSE + entorn + [lloc, "bash", "-c", f"exec 2>&1\n{ordre}"], stdin=subprocess.DEVNULL,
                       capture_output=True, text=True, encoding="utf-8", timeout=600)
    text = (r.stdout + r.stderr).replace("\r", "")
    text = re.sub(r"\*{10,}", "****", text)                                       # ratlles més curtes
    return [l.rstrip() for l in text.rstrip("\n").split("\n")] if text.strip() else []


def llegeix(fitxer):
    passos = []
    for linia in fitxer.read_text(encoding="utf-8").splitlines():
        if not linia.strip():
            continue
        m = re.match(r"^([#$>?!=])(?: (.*))?$", linia)
        if not m:
            sys.exit(f"Línia no vàlida a {fitxer.name}: {linia}")
        tipus, text = m[1], m[2] or ""
        if tipus == ">":
            passos[-1]["text"] += "\n" + text
            continue
        lloc = "control"
        if tipus in "$=" and (s := re.match(r"^\[(\w+)\] (.*)$", text, re.S)):
            lloc, text = s[1], s[2]
        passos.append({"tipus": tipus, "text": text, "lloc": lloc})
    return passos


def reprodueix(fitxer, mode, events=None):
    fallades, sortida, rellotge = 0, [], [0.3]

    def escriu(text, pausa=0.0):
        if events is not None:
            events.append([round(rellotge[0], 3), "o", text])
            rellotge[0] += pausa
        elif mode != "prova":
            print(text.replace("\r\n", "\n"), end="", flush=True)

    for p in llegeix(fitxer):
        if p["tipus"] == "=":
            executa(p["lloc"], p["text"], False)
        elif p["tipus"] == "#":
            escriu(f"\r\n\x1b[1m# {p['text']}\x1b[0m\r\n", 2.0)
        elif p["tipus"] == "$":
            qui = "alumne@control" if p["lloc"] == "control" else f"root@{p['lloc']}"
            escriu(f"\x1b[36m{qui}:\x1b[0m$ ", 0.3)
            if mode == "manual":
                input()
            text = p["text"].replace("\n", "\r\n  ")
            for c in text if events is not None else [text]:
                escriu(c, 0.022)
            if mode == "manual":
                input()
            else:
                escriu("\r\n", 0.4)
            sortida = executa(p["lloc"], p["text"], mode == "manual" or events is not None)
            for linia in sortida:
                escriu(linia + "\r\n", 0.05)
            rellotge[0] += 1.8
        elif mode == "prova":
            net = " ".join(ANSI.sub("", " ".join(sortida)).split())
            if (" ".join(p["text"].split()) in net) != (p["tipus"] == "?"):
                fallades += 1
                print(f"   FALLA {fitxer.stem}: {'falta' if p['tipus'] == '?' else 'sobra'} «{p['text']}»")
                print("\n".join("         | " + ANSI.sub("", l) for l in sortida[-60:]))
    return fallades


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("demo", nargs="?", default="")
    a.add_argument("--prova", action="store_true")
    a.add_argument("--grava", type=pathlib.Path)
    a.add_argument("--llista", action="store_true")
    o = a.parse_args()
    if not re.fullmatch(r"[a-z0-9-]*", o.demo):
        sys.exit("Nom de demo no vàlid")
    fitxers = sorted(AQUI.glob(f"{o.demo}*.demo"))
    if not fitxers:
        sys.exit(f"No trobo la demo «{o.demo}»")
    if o.llista:
        for f in fitxers:
            print(f"{f.stem:22} {f.read_text(encoding='utf-8').splitlines()[0][2:]}")
        return 0
    if o.prova or o.grava:
        fallades = 0
        for f in fitxers:
            print(f"=== {f.stem}", flush=True)
            events = [] if o.grava else None
            fallades += reprodueix(f, "prova", events)
            if o.grava:
                o.grava.mkdir(parents=True, exist_ok=True)
                cap = {"version": 2, "width": 122, "height": 30, "title": f.stem}
                (o.grava / f"{f.stem}.cast").write_text(
                    "".join(json.dumps(e, ensure_ascii=False) + "\n" for e in [cap, *events]), encoding="utf-8")
                pla = ANSI.sub("", "".join(e[2] for e in events)).replace("\r\n", "\n")
                (o.grava / f"{f.stem}.txt").write_text(pla.strip() + "\n", encoding="utf-8")
        print(f"\n{len(fitxers)} demos, {fallades} comprovacions fallades")
        return int(fallades > 0)
    if len(fitxers) > 1:
        sys.exit("Tria'n una: " + ", ".join(f.stem for f in fitxers))
    return reprodueix(fitxers[0], "manual")


if __name__ == "__main__":
    sys.exit(main())
