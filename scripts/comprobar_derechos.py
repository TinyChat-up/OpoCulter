#!/usr/bin/env python3
"""Comprobación de derechos (fase 07 §5, guideline 5.2 de Apple). Sale con 1 si algo falla.

Uso: python3 scripts/comprobar_derechos.py [ruta/Educulter.app]

1. Textos literarios que la app muestra (textos de lectura, ítems y textos base de los exámenes):
   autor fallecido antes de 1946 (más de 80 años) y año anotado. Los protegidos no llevan texto.
2. Catálogo de literatura: un autor con `fragmentosPermitidos` tiene que haber muerto antes de 1946.
3. Exámenes oficiales: los PDF de docs/examenes/oficiales/ coinciden con el SHA-256 de FUENTES.md,
   y cada enunciado está literal en el texto extraído (o su diferencia está en CORRECCIONES_OCR.md).
4. Textos protegidos (Salinas, Laforet): ni en el contenido ni, si se pasa, en el .app del archive.
"""
import glob
import hashlib
import json
import pathlib
import re
import sys
import unicodedata

RAIZ = pathlib.Path(__file__).resolve().parent.parent
CONTENIDO = RAIZ / "Educulter/Content"
LIMITE = 1946
# Frases de los textos protegidos de los cuadernillos de 2019 (FUENTES.md §3).
PROTEGIDOS = {
    "Pedro Salinas, La voz a ti debida": ["me llamaras"],
    "Carmen Laforet, Nada": ["baile de luces que hacían los faroles", "maraña de callejuelas", "Le di dos pesetas"],
}

fallos, avisos, informe = [], [], []


def cargar(p):
    return json.loads(pathlib.Path(p).read_text(encoding="utf-8"))


# 1. Textos literarios mostrados
literarios = []
for t in cargar(CONTENIDO / "textos/textos.json"):
    p = t["procedencia"]
    if p["tipo"] != "original":
        literarios.append((t["id"], p.get("autorTexto"), p.get("anioMuerteAutor"), "texto de lectura"))
for f in sorted(glob.glob(str(CONTENIDO / "items/*.json"))):
    for i in cargar(f):
        p = i.get("procedencia", {})
        if p.get("tipo") != "original":
            literarios.append((i["id"], p.get("autorTexto"), p.get("anioMuerteAutor"), "ítem"))
for f in sorted(glob.glob(str(CONTENIDO / "tribunal/20*.json"))):
    d = cargar(f)
    tb = d.get("textoBase")
    if not tb:
        continue
    nombre = pathlib.Path(f).stem
    if tb.get("protegido"):
        if tb.get("texto"):
            fallos.append(f"{nombre}: el texto protegido de {tb.get('autor')} viaja en la app")
        informe.append((nombre, tb.get("autor"), tb.get("anioMuerteAutor"), "examen (protegido: solo la referencia)"))
    else:
        literarios.append((nombre, tb.get("autor"), tb.get("anioMuerteAutor"), "texto base de examen"))
for ident, autor, muerte, uso in literarios:
    if muerte is None:
        fallos.append(f"{ident}: {autor or 'sin autor'} sin año de fallecimiento anotado ({uso})")
    elif muerte >= LIMITE:
        fallos.append(f"{ident}: {autor} murió en {muerte} (≥ {LIMITE}) y su texto se muestra ({uso})")
    informe.append((ident, autor, muerte, uso))

# 2. Catálogo de literatura (nombres, títulos y fechas: datos, no textos)
lit = cargar(CONTENIDO / "literatura/literatura.json")
con_fragmentos = [a for a in lit["autores"] if a.get("fragmentosPermitidos")]
for a in con_fragmentos:
    anonimo = a["nombre"].startswith("Anónimo")
    if a.get("muerte") is None and not anonimo:
        fallos.append(f"literatura: {a['nombre']} con fragmentos permitidos y sin año de fallecimiento")
    elif a.get("muerte") is not None and a["muerte"] >= LIMITE:
        fallos.append(f"literatura: {a['nombre']} (†{a['muerte']}) con fragmentos permitidos")
    elif anonimo and min((o.get("anio") or 9999) for o in a["obras"]) >= 1900:
        fallos.append(f"literatura: {a['nombre']} anónimo moderno con fragmentos permitidos")

# 3. Exámenes oficiales
fuentes = (RAIZ / "docs/examenes/FUENTES.md").read_text(encoding="utf-8")
registrados = re.findall(r"\| `([^`]+\.pdf)` \|.*?\| `([0-9a-f]{64})` \|", fuentes)
if len(registrados) < 10:
    fallos.append(f"FUENTES: solo {len(registrados)} PDF con SHA-256 completo")
for archivo, esperado in registrados:
    ruta = RAIZ / "docs/examenes/oficiales" / archivo
    if not ruta.exists():
        fallos.append(f"FUENTES: falta {archivo}")
        continue
    h = hashlib.sha256(ruta.read_bytes()).hexdigest()
    if h != esperado:
        fallos.append(f"FUENTES: {archivo} no coincide con su SHA-256 ({h[:8]}…{h[-6:]})")
    else:
        informe.append((archivo, "SHA-256", "coincide", "PDF oficial"))


def normal(s):
    s = unicodedata.normalize("NFC", s)
    s = re.sub(r"-\n", "", s)          # palabras partidas a final de renglón
    s = re.sub(r"[\s_^]+", "", s)       # espacios, saltos y huecos «___» / «^___»
    return s.replace("’", "'").replace("“", '"').replace("”", '"').replace("—", "-").replace("–", "-")


correcciones = (RAIZ / "docs/examenes/CORRECCIONES_OCR.md").read_text(encoding="utf-8")
literales = no_literales = 0
sin_documentar = []
for f in sorted(glob.glob(str(CONTENIDO / "tribunal/20*.json"))):
    d = cargar(f)
    nombre = pathlib.Path(f).stem                 # 2024_ordinaria
    anio, tipo = nombre.split("_")
    txt = RAIZ / f"docs/examenes/texto/{anio}_comun{'' if anio == '2017' else '_' + tipo}.txt"
    fuente = normal(txt.read_text(encoding="utf-8")) if txt.exists() else ""
    etiqueta = f"{anio} {'O' if tipo == 'ordinaria' else 'A'}"
    for q in d["preguntas"]:
        if normal(q["enunciado"]) in fuente:
            literales += 1
            continue
        no_literales += 1
        codigo = ("L" if q["area"] == "LEN" else "M") + str(q.get("numeroEnArea", q["numero"]))
        # Documentada si CORRECCIONES_OCR.md nombra el examen y la pregunta en la misma fila.
        if not any(etiqueta in fila and re.search(rf"\b{codigo}\b", fila) for fila in correcciones.splitlines()):
            sin_documentar.append(f"{etiqueta} {codigo}")
informe.append(("Enunciados oficiales", f"{literales} literales", f"{no_literales} con transcripción documentada o pendiente", "exámenes"))
for s in sin_documentar:
    avisos.append(f"enunciado {s}: no es literal respecto al .txt y no figura en CORRECCIONES_OCR.md (revisar a mano)")

# 4. Textos protegidos: ni en el contenido ni en el archive
def buscar(raiz, etiqueta):
    for p in pathlib.Path(raiz).rglob("*"):
        if not p.is_file() or p.suffix.lower() in {".png", ".jpg", ".car", ".pdf"}:
            continue
        try:
            datos = p.read_bytes().decode("utf-8", errors="ignore")
        except OSError:
            continue
        for obra, frases in PROTEGIDOS.items():
            for frase in frases:
                if frase in datos:
                    fallos.append(f"{etiqueta}: «{frase}» ({obra}) aparece en {p.relative_to(raiz)}")


buscar(CONTENIDO, "contenido")
if len(sys.argv) > 1:
    buscar(sys.argv[1], "archive")
    informe.append(("Archive", "sin textos protegidos" if not any(f.startswith("archive") for f in fallos) else "CON textos protegidos", "", sys.argv[1]))

for i in informe:
    print(" · ".join(str(x) for x in i if x != ""))
for a in avisos:
    print("AVISO:", a)
for f in fallos:
    print("FALLO:", f)
print(f"{len(literarios)} textos literarios, {len(con_fragmentos)} autores con fragmentos permitidos, {literales + no_literales} enunciados oficiales.")
sys.exit(1 if fallos else 0)
