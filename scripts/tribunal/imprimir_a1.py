#!/usr/bin/env python3
"""Genera los cuadernillos A4 sin soluciones de los simulacros propios.

Requiere ReportLab y DejaVu Sans/Serif (paquete fonts-dejavu-core en Debian).
Uso: python3 scripts/tribunal/imprimir_a1.py [--destino CARPETA] [--fuentes CARPETA]
Para reproducir los mismos bytes, usar ReportLab 4.4.9 y DejaVu 2.37.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import re
from xml.sax.saxutils import escape

from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from reportlab.platypus import Paragraph

ORIGEN = Path(__file__).resolve().parents[2] / "Educulter/Content/tribunal/originales"
ANCHO, ALTO = A4
MARGEN = 17 * mm
DERECHA = ANCHO - MARGEN
CUERPO = DERECHA - MARGEN
SUELO = 20 * mm
TOPE = ALTO - 32 * mm
TRAZO = HexColor("#747474")
LETRA = HexColor("#181818")
TENUE = HexColor("#484848")
FONDO_SUAVE = HexColor("#F2F2F2")

# Hojas de respuesta: cada etiqueta nombra una respuesta YA solicitada en el enunciado.
# ("pautas", n) pone un recuadro de n renglones; ("tabla", encabezados, filas) no
# presupone ninguna categoría de respuesta; ("campos", (etiqueta, n), ...) abre
# un espacio por componente. No existe plantilla genérica de reserva.
LENGUA = {
    "SIM.DEMO.01": {
        "L01": ("campos", ("Propósito", 2), ("Detalle del texto", 2)),
        "L02": ("campos", ("Sujeto", 1), ("Complemento directo", 1), ("Justificación", 2)),
    },
    "SIM.OR.01": {
        "L01": ("pautas", 7),
        "L02": ("campos", ("Interpretación", 2), ("Detalle del final", 2)),
        "L03": ("campos", ("Modalidad textual", 1), ("Primer rasgo", 1), ("Segundo rasgo", 1)),
        "L04": ("tabla", ("Infinitivo", "Persona", "Número", "Tiempo", "Modo"), 1),
        "L05": ("campos", ("Sujeto", 1), ("Predicado", 1), ("Función de «la mesa»", 1)),
        "L06": ("campos", ("«sin»", 1), ("«ella»", 1), ("«pero»", 1)),
        "L07": ("campos", ("Sustantivo derivado", 1), ("Sufijo", 1), ("Oración original", 2)),
        "L08": ("pautas", 4),
        "L09": ("campos", ("Referente", 1), ("Explicación del cambio", 2), ("Forma resultante", 1)),
        "L10": ("pautas", 4),
    },
    "SIM.OR.02": {
        "L01": ("pautas", 7),
        "L02": ("campos", ("Cambio de actitud", 2), ("Primer detalle", 1), ("Segundo detalle", 1)),
        "L03": ("campos", ("Tipo de secuencia", 1), ("Primer rasgo", 1), ("Segundo rasgo", 1)),
        "L04": ("campos", ("Significado", 2), ("Expresión equivalente", 1)),
        "L05": ("campos", ("Conector", 1), ("Partes que enlaza", 3)),
        "L06": ("campos", ("Sujeto", 1), ("Predicado", 1), ("Función de «las averías»", 1), ("Función de «en un cuaderno»", 1)),
        "L07": ("campos", ("Persona y número", 1), ("Tiempo y modo", 1), ("Frase reescrita", 2)),
        "L08": ("campos", ("División en sílabas", 1), ("Sílaba tónica", 1), ("Explicación", 2)),
        "L09": ("pautas", 4),
        "L10": ("pautas", 4),
    },
    "SIM.OR.03": {
        "L01": ("pautas", 8),
        "L02": ("campos", ("Inferencia", 2), ("Primer dato", 1), ("Segundo dato", 1)),
        "L03": ("campos", ("Modalidad discursiva", 1), ("Primer rasgo", 1), ("Segundo rasgo", 1)),
        "L04": ("campos", ("Modalidad", 1), ("Marca lingüística", 1), ("Interrogativa", 2)),
        "L05": ("campos", ("Sujeto y predicado", 2), ("Complementos del verbo principal", 2),
                ("Función de la subordinada", 1), ("Pronombre «que»", 2)),
        "L06": ("mixto", ("Forma", "Infinitivo", "Persona", "Número", "Tiempo", "Modo"),
                ("habían marcado", "podamos"), "Forma en condicional compuesto"),
        "L07": ("pautas", 5),
        "L08": ("campos", ("«bajo»", 1), ("«volvía»", 1), ("«quienes»", 1), ("«de»", 1), ("«principio»", 1)),
        "L09": ("campos", ("Significado en el texto", 2), ("Primera oración", 2), ("Segunda oración", 2)),
        "L10": ("pautas", 5),
    },
}

# (altura del borrador en mm, rótulos del resultado final). Un hueco único agrupa
# los resultados cuando desglosarlos introduciría una estrategia que no se pide.
MATEMATICAS = {
    "SIM.DEMO.01": {
        "M01": (56, ("Sobres que quedan",)),
        "M02": (48, ("Superficie para cultivar",)),
    },
    "SIM.OR.01": {
        "M01": (49, ("Personas sin prismáticos",)),
        "M02": (46, ("Precio final", "Variación porcentual")),
        "M03": (45, ("Longitud total",)),
        "M04": (52, ("Área exacta", "Área aproximada")),
        "M05": (47, ("Hora de la primera coincidencia",)),
        "M06": (47, ("Ambos números",)),
        "M07": (46, ("Probabilidad",)),
        "M08": (48, ("Media", "Mediana", "Medida que aumentaría")),
        "M09": (50, ("Altura del agua",)),
        "M10": (45, ("Recorrido",)),
    },
    "SIM.OR.02": {
        "M01": (48, ("Capacidad", "¿Cabe el líquido?")),
        "M02": (49, ("Objetos destinados a piezas", "Fracción del total")),
        "M03": (50, ("Tiempo total",)),
        "M04": (47, ("Precio final", "Variación porcentual")),
        "M05": (56, ("Área resultante",)),
        "M06": (50, ("Media y mediana", "Cambio de cada medida")),
        "M07": (50, ("Número máximo de lotes", "Contenido de cada lote")),
        "M08": (46, ("Probabilidad",)),
        "M09": (51, ("Fecha de la primera coincidencia",)),
        "M10": (52, ("Cajas completas", "Dinero que queda")),
    },
    "SIM.OR.03": {
        "M01": (49, ("Metros pendientes", "Fracción pendiente")),
        "M02": (52, ("Coste final", "Dinero que queda")),
        "M03": (49, ("Escala numérica", "Longitud en el plano")),
        "M04": (52, ("Área disponible",)),
        "M05": (49, ("Número de lotes", "Piezas de cada tipo por lote")),
        "M06": (48, ("Hora de la primera coincidencia",)),
        "M07": (47, ("Probabilidad",)),
        "M08": (53, ("Media", "Mediana", "Frecuencia relativa en %")),
        "M09": (53, ("Viajes en total", "Hora de finalización")),
        "M10": (46, ("Etiquetas necesarias", "Etiquetas que sobran o faltan")),
    },
}


def texto(c, s, x, y, font="Sans", size=9, color=LETRA):
    c.setFont(font, size)
    c.setFillColor(color)
    c.drawString(x, y, s)


def linea(c, x1, x2, y, color=TRAZO):
    c.setLineWidth(0.55)
    c.setStrokeColor(color)
    c.line(x1, y, x2, y)


def para(t, font="Sans", size=10.6, leading=15, color=LETRA):
    # Las marcas del JSON son negritas de las palabras que el enunciado pide analizar.
    s = re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", escape(t))
    return Paragraph(s, ParagraphStyle("texto", fontName=font, fontSize=size, leading=leading, textColor=color))


def parrafos(c, ps, y, x=MARGEN, ancho=CUERPO, gap=4):
    for p in ps:
        _, altura = p.wrap(ancho, ALTO)
        if c:
            p.drawOn(c, x, y - altura)
        y -= altura + gap
    return y


def caja(c, y, alto, ancho=CUERPO, x=MARGEN, pautas=0):
    if c:
        c.setStrokeColor(TRAZO)
        c.setLineWidth(0.65)
        c.rect(x, y - alto, ancho, alto)
        for i in range(1, pautas):
            linea(c, x + 7, x + ancho - 7, y - i * (alto / pautas))
    return y - alto


def campos(c, y, campos_):
    for etiq, n in campos_:
        if c:
            texto(c, etiq, MARGEN, y - 9, "Bold", 8.5, TENUE)
        y = caja(c, y - 14, max(19, n * 16), pautas=n) - 6
    return y + 6


def tabla(c, y, titulos, filas):
    n = len(titulos)
    tam = CUERPO / n
    alto_cab = 19
    alto_fila = 28
    alto = alto_cab + len(filas) * alto_fila
    if c:
        c.setFillColor(FONDO_SUAVE)
        c.rect(MARGEN, y - alto_cab, CUERPO, alto_cab, fill=1, stroke=0)
        caja(c, y, alto)
        for i, t in enumerate(titulos):
            x = MARGEN + i * tam
            texto(c, t, x + 6, y - 13, "Bold", 8.3, TENUE)
            if i:
                c.line(x, y, x, y - alto)
        for j, r in enumerate(filas):
            top = y - alto_cab - j * alto_fila
            linea(c, MARGEN, DERECHA, top)
            if r:
                texto(c, r, MARGEN + 6, top - 17, "Sans", 7.6, TENUE)
    return y - alto


def respuesta(c, y, plan, area):
    if area == "Matemáticas":
        h, etiquetas = plan
        if c:
            texto(c, "Espacio de trabajo", MARGEN, y - 9, "Bold", 8.5, TENUE)
        y = caja(c, y - 14, h * mm) - 11
        n = len(etiquetas)
        sep = 6
        ancho = (CUERPO - sep * (n - 1)) / n
        for i, etiqueta in enumerate(etiquetas):
            x = MARGEN + i * (ancho + sep)
            if c:
                texto(c, etiqueta, x + 6, y - 11, "Bold", 8.3, TENUE)
            caja(c, y, 35, ancho, x)
        return y - 35
    modo, *args = plan
    if modo == "pautas":
        return caja(c, y, args[0] * 16, pautas=args[0])
    if modo == "campos":
        return campos(c, y, args)
    if modo == "tabla":
        return tabla(c, y, args[0], [""] * args[1])
    if modo == "mixto":
        return campos(c, tabla(c, y, args[0], args[1]) - 8, [(args[2], 1)])
    raise ValueError(f"Plantilla no contemplada: {modo}")


def pregunta(c, y, q, plan, area):
    if c:
        texto(c, q["id"] + " ·", MARGEN, y - 10.6, "Bold", 9.2)
    y = parrafos(c, [para(q["enunciado"])], y, MARGEN + 38, CUERPO - 38, gap=7)
    return respuesta(c, y, plan, area)


def lectura(c, y, datos):
    if c:
        texto(c, "TEXTO DE LECTURA", MARGEN, y - 10, "Bold", 8.5, TENUE)
        texto(c, "Nombre", MARGEN, y - 34, size=9)
        linea(c, MARGEN + 43, MARGEN + 279, y - 36)
        texto(c, "Fecha", MARGEN + 303, y - 34, size=9)
        linea(c, MARGEN + 337, DERECHA, y - 36)
    y -= 56
    return parrafos(c, [para(t) for t in datos["texto"].splitlines() if t.strip()], y, gap=7) - 13


def cabecera(c, y, d, area, primera):
    if c:
        texto(c, "EDUCULTER  /  TRIBUNAL", MARGEN, ALTO - 16 * mm, "Bold", 9)
        c.setFont("Sans", 8.5)
        c.setFillColor(TENUE)
        c.drawRightString(DERECHA, ALTO - 16 * mm, d["id"])
        linea(c, MARGEN, DERECHA, ALTO - 21 * mm, color=LETRA)
        texto(c, "01  /  LENGUA" if area == "Lengua" else "02  /  MATEMÁTICAS", MARGEN, y, "Bold", 9, TENUE)
    return parrafos(c, [para(d["titulo"], "Serif", 21 if primera else 17,
                             25 if primera else 21)], y - 11, gap=11)


def planificar(d):
    paginas = []
    for area, clave, planes in (("Lengua", "lengua", LENGUA[d["id"]]), ("Matemáticas", "matematicas", MATEMATICAS[d["id"]])):
        items = d[clave]
        ids = [q["id"] for q in items]
        if len(set(ids)) != len(ids) or set(ids) != set(planes):
            raise ValueError(f"IDs incoherentes para {d['id']} / {area}: {ids}")
        actual = []
        primera = area == "Lengua"
        y = cabecera(None, TOPE, d, area, primera)
        if primera:
            y = lectura(None, y, d)
        for q in items:
            plantilla = planes[q["id"]]
            fondo = pregunta(None, y, q, plantilla, area)
            if fondo < SUELO:
                if not actual and not primera:
                    raise ValueError(f"{d['id']} / {q['id']} no cabe en A4")
                paginas.append((area, primera, actual))
                primera = False
                actual = []
                y = cabecera(None, TOPE, d, area, False)
                fondo = pregunta(None, y, q, plantilla, area)
                if fondo < SUELO:
                    raise ValueError(f"{d['id']} / {q['id']} no cabe en A4")
            actual.append((q, plantilla))
            y = fondo - 18
        paginas.append((area, primera, actual))
    return paginas


def escribir(d, salida):
    paginas = planificar(d)
    pdf = canvas.Canvas(str(salida), pagesize=A4, invariant=True, pageCompression=True)
    pdf.setAuthor("EduCulter")
    pdf.setTitle("Tribunal · " + d["titulo"])
    pdf.setSubject("Simulacro propio de práctica A1 · Cuadernillo sin soluciones")
    pdf.setCreator("EduCulter · Generador A4")
    for n, (area, primera, items) in enumerate(paginas, 1):
        y = cabecera(pdf, TOPE, d, area, primera)
        if primera:
            y = lectura(pdf, y, d)
        for q, plantilla in items:
            y = pregunta(pdf, y, q, plantilla, area) - 18
        linea(pdf, MARGEN, DERECHA, 16 * mm)
        texto(pdf, "SIMULACRO PROPIO  ·  A1 MADRID  ·  CUADERNILLO SIN SOLUCIONES", MARGEN,
              11 * mm, "Bold", 7.6, TENUE)
        pdf.setFont("Bold", 8)
        pdf.drawRightString(DERECHA, 11 * mm, f"{n} / {len(paginas)}")
        pdf.showPage()
    pdf.save()
    return len(paginas)


def sha256(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--destino", type=Path, default=ORIGEN / "papel")
    parser.add_argument("--fuentes", type=Path, default=Path("/usr/share/fonts/truetype/dejavu"))
    args = parser.parse_args()
    for nombre, fichero in (("Sans", "DejaVuSans.ttf"), ("Bold", "DejaVuSans-Bold.ttf"), ("Serif", "DejaVuSerif-Bold.ttf")):
        pdfmetrics.registerFont(TTFont(nombre, str(args.fuentes / fichero)))
    pdfmetrics.registerFontFamily("Sans", normal="Sans", bold="Bold")
    args.destino.mkdir(parents=True, exist_ok=True)
    manifest = {}
    catalogo = {r["id"]: r for r in json.loads((ORIGEN / "Catalogo-tribunal.json").read_text())["simulacros"]}
    # El catálogo usa SHA-256 de los bytes del archivo, no de un JSON normalizado.
    fuentes = {}
    for original in sorted(ORIGEN.glob("SIM.*.json")):
        d = json.loads(original.read_text(encoding="utf-8"))
        id_ = d["id"]
        meta = catalogo[id_]
        if id_ in fuentes or meta["datos"] != original.name or meta["sha256Datos"] != sha256(original):
            raise ValueError(f"{id_}: el original no coincide con el catálogo")
        fuentes[id_] = (original, d)
    if set(fuentes) != set(LENGUA) or set(fuentes) != set(MATEMATICAS) or set(fuentes) != set(catalogo):
        raise ValueError("El lote de originales no coincide con las plantillas y el catálogo")
    for id_, (original, d) in fuentes.items():
        salida = args.destino / f"{id_}.pdf"
        paginas = escribir(d, salida)
        manifest[id_] = {"revision": catalogo[id_]["revision"], "sha256Datos": sha256(original), "sha256PDF": sha256(salida)}
        print(f"{salida.name}: {paginas} páginas")
    (args.destino / "manifiesto.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
