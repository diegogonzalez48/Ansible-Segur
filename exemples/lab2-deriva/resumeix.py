#!/usr/bin/env python3
"""Fa l'informe a partir de les sortides JSON d'Ansible.

Ús: resumeix.py CARPETA   (hi llegeix deriva.json i auditoria.json; hi escriu informe.md i resum.json)
A resum.json només hi ha recomptes: és l'únic que surt del node de control.
"""
import json
import pathlib
import sys


def llegeix(cami):
    text = cami.read_text(encoding="utf-8")
    return json.loads(text[text.index("{"):])           # abans del JSON hi pot haver avisos


def main():
    carpeta = pathlib.Path(sys.argv[1])
    servidors, no_respon = {}, set()
    for nom, titol in (("deriva", "Ha canviat"), ("auditoria", "Hi és de més")):
        dades = llegeix(carpeta / f"{nom}.json")
        for servidor, s in dades["stats"].items():
            servidors.setdefault(servidor, [])
            if s["unreachable"]:
                no_respon.add(servidor)
        for joc in dades["plays"]:
            for tasca in joc["tasks"]:
                for servidor, r in tasca["hosts"].items():
                    if r.get("unreachable"):
                        continue
                    if r.get("changed") and nom == "deriva":
                        servidors[servidor].append(f"{titol}: {tasca['task']['name']}")
                    elif r.get("failed"):
                        servidors[servidor].append(f"{titol if nom == 'auditoria' else 'Error'}: {r.get('msg', tasca['task']['name'])}")
    linies = [f"# Revisió del {carpeta.name}", ""]
    for servidor, troballes in sorted(servidors.items()):
        estat = "NO RESPON" if servidor in no_respon else f"{len(troballes)} troball{'a' if len(troballes) == 1 else 'es'}" if troballes else "bé"
        linies += [f"## {servidor}: {estat}", "", *[f"- {t}" for t in troballes], ""]
    (carpeta / "informe.md").write_text("\n".join(linies), encoding="utf-8")
    amb = sum(1 for s, t in servidors.items() if t and s not in no_respon)
    resum = {"total": len(servidors), "be": len(servidors) - amb - len(no_respon), "amb_troballes": amb,
             "troballes": sum(len(t) for s, t in servidors.items() if s not in no_respon), "no_respon": len(no_respon)}
    (carpeta / "resum.json").write_text(json.dumps(resum), encoding="utf-8")
    print("{total} servidors: {be} bé, {amb_troballes} amb troballes ({troballes}), {no_respon} no responen".format(**resum))


if __name__ == "__main__":
    main()
