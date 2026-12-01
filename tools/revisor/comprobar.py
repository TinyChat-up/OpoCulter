#!/usr/bin/env python3
"""Regla de bloqueo del revisor: una plantilla en rojo no puede estar «aprobada».

Lee docs/revision/revisor.json (lo escribe tools/revisor/revisar.py) y las plantillas de
Educulter/Content/plantillas. Sale con 1 si alguna plantilla aprobada está en rojo, si el informe es
de otra versión del contenido (plantillas añadidas, quitadas o cambiadas desde la última revisión) o
si no hay informe.

Flujo del Mac, antes de cada fusión (ver tools/revisor/README.md):
    python3 tools/revisor/revisar.py --exportar && python3 tools/revisor/comprobar.py
"""
import glob
import hashlib
import json
import pathlib
import sys

RAIZ = pathlib.Path(__file__).resolve().parent.parent.parent
INFORME = RAIZ / "docs/revision/revisor.json"


def huella_plantillas():
    h = hashlib.sha256()
    for f in sorted(glob.glob(str(RAIZ / "Educulter/Content/plantillas/*.json"))):
        h.update(pathlib.Path(f).read_bytes())
    return h.hexdigest()[:16]


def comprobar(informe, plantillas_actuales):
    """Lista de fallos. `informe`: dict de revisor.json; `plantillas_actuales`: {id: estado}."""
    fallos = []
    revisadas = {r["plantilla"]: r for r in informe["plantillas"] if not r.get("estatico")}
    for pid, estado in sorted(plantillas_actuales.items()):
        r = revisadas.get(pid)
        if r is None:
            fallos.append(f"{pid}: no está en el informe del revisor (vuelve a ejecutar revisar.py)")
            continue
        if estado == "aprobado" and r["semaforo"] == "rojo":
            rojos = [f"{c['id']} {c['nombre']}" for c in r["criterios"] if c["color"] == "rojo"]
            fallos.append(f"{pid}: aprobada y en rojo ({'; '.join(rojos)})")
    return fallos


def main():
    if not INFORME.exists():
        print("FALLO: no hay docs/revision/revisor.json; ejecuta python3 tools/revisor/revisar.py --exportar")
        return 1
    informe = json.loads(INFORME.read_text(encoding="utf-8"))
    actuales = {}
    for f in sorted(glob.glob(str(RAIZ / "Educulter/Content/plantillas/*.json"))):
        for t in json.loads(pathlib.Path(f).read_text(encoding="utf-8")):
            actuales[t["id"]] = t["validacion"]["estado"]
    fallos = comprobar(informe, actuales)
    huella = huella_plantillas()
    if informe.get("volcado", {}).get("huella_plantillas") not in (None, huella):
        fallos.append("el informe es de otra versión de las plantillas: vuelve a ejecutar revisar.py --exportar")
    for f in fallos:
        print("FALLO:", f)
    aprobadas = sum(1 for e in actuales.values() if e == "aprobado")
    print(f"{aprobadas} plantillas aprobadas revisadas; {len(fallos)} fallos.")
    return 1 if fallos else 0


if __name__ == "__main__":
    sys.exit(main())
