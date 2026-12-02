#!/usr/bin/env python3
"""Verifica EduCulter desde Linux o macOS. No firma, archiva ni distribuye."""
import argparse
from collections import Counter
import hashlib
import plistlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

RAIZ = Path(__file__).resolve().parents[1]
CONTENIDO = RAIZ / "Educulter/Content"


def exigir(condicion, mensaje):
    if not condicion:
        raise SystemExit(f"ERROR: {mensaje}")


def leer(ruta):
    return json.loads(ruta.read_text(encoding="utf-8"))


def verificar_banco():
    items = [item for archivo in sorted((CONTENIDO / "items").glob("*.json")) for item in leer(archivo)]
    aprobados = [item for item in items if item["validacion"]["estado"] == "aprobado"]
    por_area = Counter(item["competencia"].split(".")[0] for item in aprobados)
    recuento = leer(CONTENIDO / "recuento.json")
    catalogo = leer(CONTENIDO / "catalogo.json")
    exigir(set(por_area).issubset({area["id"] for area in catalogo["areas"]}),
           "Se encontró una competencia con área desconocida.")
    exigir(recuento["version"] == catalogo["version"], "Recuento y catálogo tienen versiones distintas.")
    exigir(recuento["estaticos"] == len(aprobados), "El recuento no coincide con los ítems estáticos aprobados.")
    exigir(recuento["total"] == recuento["estaticos"] + recuento["generados"] == sum(recuento["porArea"].values()),
           "El total no coincide con la suma por área o con fijos + generados.")
    exigir(set(recuento["porArea"]) == set(por_area)
           and all(recuento["porArea"][a] >= n for a, n in por_area.items()), "Recuento imposible por área.")
    print(f"Banco coherente: {len(aprobados)} ejercicios estáticos aprobados; el total generado no se recalcula aquí.", flush=True)


def verificar_transferencia():
    fuente = (RAIZ / "Educulter/Features/Tribunal/RetoTransferenciaA1.swift").read_text(encoding="utf-8")
    ids = re.findall(r'\.init\(id: "(TR\.[^"]+)"', fuente)
    competencias = re.findall(r'competencias:\s*\[("[^\]]+)\]', fuente)
    exigir(len(ids) >= 6 and len(ids) == len(set(ids)) == len(competencias),
           "El catálogo de retos perdió entradas, tiene IDs repetidos o alguna no declara competencias.")

    def codigos(obj):
        if isinstance(obj, dict):
            if isinstance(obj.get("id"), str):
                yield obj["id"]
            for valor in obj.values():
                yield from codigos(valor)
        if isinstance(obj, list):
            for valor in obj:
                yield from codigos(valor)

    catalogo = set(codigos(leer(CONTENIDO / "catalogo.json")))
    for reto, lista in zip(ids, competencias):
        area = reto.split(".")[1]
        enlaces = re.findall(r'"([^"]+)"', lista)
        exigir(enlaces and all(c.startswith(area + ".") and c in catalogo for c in enlaces),
               f"{reto} enlaza una competencia inexistente o de otra área.")
    print(f"Transferencia: {len(ids)} retos con IDs únicos y competencias válidas.", flush=True)


def verificar_papel():
    originales = CONTENIDO / "tribunal" / "originales"
    papel = originales / "papel"
    catalogo = leer(originales / "Catalogo-tribunal.json")["simulacros"]
    manifiesto = leer(papel / "manifiesto.json")
    ids = {e["id"] for e in catalogo}
    exigir(set(manifiesto) == ids and {ruta.stem for ruta in papel.glob("*.pdf")} == ids,
           "Falta un cuadernillo o hay un PDF sobrante.")
    for entrada in catalogo:
        identificador = entrada["id"]
        m = manifiesto[identificador]
        datos = (originales / entrada["datos"]).read_bytes()
        pdf = (papel / (identificador + ".pdf")).read_bytes()
        exigir(m["revision"] == entrada["revision"]
               and m["sha256Datos"] == entrada["sha256Datos"] == hashlib.sha256(datos).hexdigest(),
               f"{identificador}: PDF vinculado a otros datos o a otra revisión.")
        exigir(pdf.startswith(b"%PDF-") and m["sha256PDF"] == hashlib.sha256(pdf).hexdigest(),
               f"{identificador}: PDF manipulado o dañado.")
    print(f"Papel: {len(ids)} PDF verificados contra sus fuentes y su manifiesto.", flush=True)


def verificar_monetizacion():
    local = leer(RAIZ / "Educulter.storekit")
    productos = local["products"]
    exigir(len(productos) == 1 and productos[0]["type"] == "NonConsumable",
           "La tienda local debe contener un solo desbloqueo no consumible.")
    exigir(all(not local.get(grupo) for grupo in ("subscriptionGroups", "nonRenewingSubscriptions",
                "subscriptionBundleGroups", "subscriptionSuiteGroups")), "Hay otra compra en la tienda local.")
    proyecto = (RAIZ / "Educulter.xcodeproj/project.pbxproj").read_text(encoding="utf-8")
    bundle = productos[0]["productID"].removesuffix(".premium.permanente")
    exigir(bool(re.search(rf"PRODUCT_BUNDLE_IDENTIFIER = {re.escape(bundle)};", proyecto))
           and productos[0]["productID"] == bundle + ".premium.permanente",
           "El SKU de prueba y el identificador de la app no coinciden.")
    esquema = RAIZ / "Educulter.xcodeproj/xcshareddata/xcschemes/Educulter.xcscheme"
    exigir('identifier = "../../Educulter.storekit"' in esquema.read_text(encoding="utf-8"),
           "El esquema no usa la tienda de prueba.")
    info = plistlib.loads((RAIZ / "Educulter-Info.plist").read_bytes())
    exigir(info["GADApplicationIdentifier"] == "$(ADMOB_APP_ID)"
           and info["EduculterAdMobIntersticial"] == "$(ADMOB_INTERSTICIAL_ID)",
           "El SDK no recibe identificadores separados por configuración.")
    debug = (RAIZ / "Config/Anuncios-Debug.xcconfig").read_text(encoding="utf-8")
    release = (RAIZ / "Config/Anuncios-Release.xcconfig").read_text(encoding="utf-8")
    exigir("3940256099942544~1458002511" in debug and "3940256099942544/4411468910" in debug
           and "3940256099942544" not in release, "Los IDs de anuncios de prueba se mezclaron con Release.")
    print("Monetización: tienda local de compra única, esquema e IDs de anuncios verificados.", flush=True)


def ejecutar():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--simulador", metavar="DESTINO", help="En un Mac con Xcode, añade la batería iOS. Pasa un destino de xcodebuild.")
    opciones = parser.parse_args()
    for nombre in ("validar_items.py", "validar_tribunal.py", "comprobar_derechos.py"):
        subprocess.run([sys.executable, str(RAIZ / "scripts" / nombre)], cwd=RAIZ, check=True)
    verificar_banco()
    verificar_transferencia()
    verificar_papel()
    verificar_monetizacion()
    if not opciones.simulador:
        print("Validación de datos completada. No se ha compilado ni ejecutado la app iOS.", flush=True)
        return
    exigir(shutil.which("xcodebuild"), "Hace falta Xcode para ejecutar la batería iOS.")
    subprocess.run(
        ["xcodebuild", "test", "-project", "Educulter.xcodeproj", "-scheme", "Educulter",
         "-destination", opciones.simulador, "-parallel-testing-enabled", "NO"],
        cwd=RAIZ, check=True,
    )


if __name__ == "__main__":
    try:
        ejecutar()
    except subprocess.CalledProcessError as error:
        raise SystemExit(error.returncode) from error
