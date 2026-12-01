#!/usr/bin/env python3
"""Enunciados oficiales literales (norma legal del encargo SINMAC §2).

Compara cada enunciado de Educulter/Content/tribunal/20*.json con el texto de referencia del PDF
oficial (docs/examenes/texto/*.txt, con las correcciones de OCR verificadas en la imagen del PDF que
lista tools/legal/diferencias.json) y extrae sus diferencias. Cada diferencia tiene que estar en la
tabla tools/legal/diferencias.json con uno de los tipos admitidos:

  - forma: maquetación, saltos de línea, viñetas, numeración (tablas en línea, separadores, letras de apartado);
  - tipografía equivalente: comillas, guiones, símbolos y unidades con el mismo valor;
  - figura: sustituida por la imagen o su descripción;
  - texto protegido: sustituido por un enlace (la remisión al cuadernillo oficial).

Cualquier otra diferencia hace fallar el comprobador (sale con 1).

Uso:
    python3 tools/legal/comprobar_oficiales.py            # comprueba (CI y flujo del Mac)
    python3 tools/legal/comprobar_oficiales.py --listar   # muestra todas las diferencias y su tipo
    python3 tools/legal/comprobar_oficiales.py --registrar  # reescribe la tabla y el .md a partir de los datos
                                                           # actuales (solo si todas tienen tipo admitido)
Solo biblioteca estándar.
"""
import argparse
import difflib
import glob
import json
import pathlib
import re
import sys
import unicodedata

RAIZ = pathlib.Path(__file__).resolve().parent.parent.parent
TABLA = pathlib.Path(__file__).resolve().parent / "diferencias.json"
MD = RAIZ / "docs/legal/DIFERENCIAS_OFICIALES.md"
ADMITIDOS = ("forma", "tipografía equivalente", "figura", "texto protegido")
MARGEN = 60

# Caracteres que, solos, son maquetación (separadores de tabla, viñetas, numeración y paréntesis de apartado).
FORMA = set("/|;:,·•()[]→.-*")
# Pares de tipografía equivalente (mismo valor): superíndices, signos de operar, grados, comillas.
EQUIVALENTES = {("²", "2"), ("³", "3"), ("⁵", "5"), ("⁶", "6"), ("⁷", "7"), ("°", "º"), ("º", "°"), ("×", "x"), ("·", "x"),
                ("−", "-"), ("–", "-"), ("«", '"'), ("»", '"')}
SUPER = str.maketrans("⁰¹²³⁴⁵⁶⁷⁸⁹", "0123456789")


RE_TOKEN = re.compile(r"\w+|[^\w\s]")
# Mobiliario de página del cuadernillo (no es enunciado): marcas de página, pies y recuadros de operaciones.
MOBILIARIO = re.compile(r"^(=====\s*Página \d+\s*=====|Página \d+ de \d+|[\d\s/]*-\s*EJEMPLAR PARA EL TRIBUNAL.*|"
                        r"OPERACIONES|ESPACIO ADICIONAL PARA OPERACIONES:?|Espacio adicional para operaciones:?|"
                        r"No escribir en esta página.*|B\s*M(ATEMÁTICAS)?|A\s*L(ENGUA.*)?|￼)$")
MARCA_PAGINA = re.compile(r"^=====\s*Página \d+\s*=====$")


def sin_mobiliario(texto):
    """Quita el mobiliario de página y los números de página (la línea con solo un número junto a una marca de página)."""
    lineas = texto.split("\n")
    fuera = set()
    for k, l in enumerate(lineas):
        t = l.strip()
        if MOBILIARIO.match(t):
            fuera.add(k)
        elif re.fullmatch(r"\d{1,2}(\s*\.\s*\d{1,2}\s*\.)?(\s+\d{1,2})?", t):
            vecinas = [lineas[j].strip() for j in (k - 2, k - 1, k + 1, k + 2) if 0 <= j < len(lineas)]
            if any(MARCA_PAGINA.match(v) for v in vecinas[1:3]) or (vecinas and any(MARCA_PAGINA.match(v) for v in vecinas)) and t.isdigit():
                fuera.add(k)
    return "\n".join(l for k, l in enumerate(lineas) if k not in fuera)


# Lo que la app pone en lugar de una figura o de un texto protegido.
RE_FIGURA = re.compile(r"\[Figura:[^\]]*\]")
RE_PROTEGIDO = re.compile(r"\[Cita del texto base protegido: consúltese en el PDF oficial\]")


def tokens(s, referencia=False):
    """Palabras, números y signos, sin espacios ni saltos; une las palabras partidas a final de renglón y
    unifica comillas y guiones. En la referencia quita el mobiliario de página."""
    s = unicodedata.normalize("NFC", s).replace("\u0007", " ").replace("\ufffc", " ")
    if referencia:
        s = sin_mobiliario(s)
    s = re.sub(r"(\w)-\n(\w)", r"\1\2", s)
    s = re.sub(r"[_^]+", " ", s)
    s = s.replace("’", "'").replace("“", '"').replace("”", '"').replace("—", "-").replace("–", "-")
    return RE_TOKEN.findall(s)


def cargar(p):
    return json.loads(pathlib.Path(p).read_text(encoding="utf-8"))


def referencia(nombre, correcciones):
    anio, tipo = nombre.split("_")
    txt = (RAIZ / f"docs/examenes/texto/{anio}_comun{'' if anio == '2017' else '_' + tipo}.txt").read_text(encoding="utf-8")
    for c in correcciones:
        if c["examen"] == nombre:
            if c["texto_extraido"] not in txt:
                raise SystemExit(f"FALLO: la corrección de OCR «{c['texto_extraido']}» ya no está en el texto de {nombre}")
            txt = txt.replace(c["texto_extraido"], c["pdf"], 1)
    return txt


def codigo(q):
    return ("L" if q["area"] == "LEN" else "M") + str(q.get("numeroEnArea", q["numero"]))


def operaciones(app, ref):
    """Diferencias entre el enunciado de la app y su zona del texto de referencia, por palabras y
    signos. Lista de (operación, fragmento de la app, fragmento oficial); vacía si es literal.
    Las descripciones de figura y las remisiones a un texto protegido salen como su propia operación."""
    ops = []
    for m in RE_FIGURA.finditer(app):
        ops.append(("figura", m.group(0), ""))
    for m in RE_PROTEGIDO.finditer(app):
        ops.append(("texto protegido", m.group(0), ""))
    limpio = RE_PROTEGIDO.sub(" ", RE_FIGURA.sub(" ", app))
    e = tokens(limpio)
    sm = difflib.SequenceMatcher(None, e, ref, autojunk=False)
    ancla = max(sm.get_matching_blocks(), key=lambda x: x.size)
    if ancla.size < 3:
        return ops + [("replace", " ".join(e), "(no se encuentra en el texto de referencia)")]
    # Zona de la pregunta: la que corresponde al enunciado alrededor del bloque común más largo, con margen.
    ini = max(0, ancla.b - ancla.a - 15)
    fin = min(len(ref), ancla.b + (len(e) - ancla.a))
    zona = ref[ini:fin]
    resto = []
    for t, i1, i2, j1, j2 in difflib.SequenceMatcher(None, e, zona, autojunk=False).get_opcodes():
        # Lo que sobra de la zona antes y después del enunciado es contexto (otra pregunta), no diferencia.
        if t == "insert" and (j1 == 0 or j2 == len(zona)) and (i1 == 0 or i1 == len(e)):
            continue
        if t != "equal":
            resto.append((t, " ".join(e[i1:i2]), " ".join(zona[j1:j2])))
    return ops + resto


def clasificar(op, app):
    """Tipo automático de una operación (None si no es de un tipo admitido evidente)."""
    t, a, o = op
    if t in ("figura", "texto protegido"):
        return t
    ta, to = a.split(), o.split()
    if all(x in FORMA for x in ta) and all(x in FORMA for x in to):
        return "forma"
    if len(ta) == len(to) and ta and all((x, y) in EQUIVALENTES or x == y or x.translate(SUPER) == y for x, y in zip(ta, to)):
        return "tipografía equivalente"
    return None


def diferencias():
    tabla = cargar(TABLA) if TABLA.exists() else {"correcciones_referencia": [], "diferencias": []}
    res = []
    for f in sorted(glob.glob(str(RAIZ / "Educulter/Content/tribunal/20*.json"))):
        d = cargar(f)
        nombre = pathlib.Path(f).stem
        ref = tokens(referencia(nombre, tabla["correcciones_referencia"]), referencia=True)
        for q in d["preguntas"]:
            ops = operaciones(q["enunciado"], ref)
            if ops:
                res.append({"examen": nombre, "pregunta": codigo(q), "enunciado": q["enunciado"], "soloConsulta": q.get("soloConsulta", False),
                            "ops": [list(o) for o in ops]})
    return tabla, res


def comprobar(tabla, res):
    """Fallos: diferencias sin registrar, registradas con tipo no admitido o registradas que ya no existen."""
    fallos = []
    registradas = {}
    for e in tabla["diferencias"]:
        if e["tipo"] not in ADMITIDOS:
            fallos.append(f"{e['id']} ({e['examen']} {e['pregunta']}): tipo «{e['tipo']}» no admitido")
        for op in e["ops"]:
            registradas[(e["examen"], e["pregunta"], tuple(op))] = e
    vistas = set()
    for r in res:
        for op in r["ops"]:
            k = (r["examen"], r["pregunta"], tuple(op))
            if k not in registradas:
                fallos.append(f"{r['examen']} {r['pregunta']}: diferencia sin registrar ({op[0]}: app «{op[1][:60]}» / oficial «{op[2][:60]}»)")
            vistas.add(k)
    for k, e in registradas.items():
        if k not in vistas:
            fallos.append(f"{e['id']} ({k[0]} {k[1]}): registrada pero ya no aparece (actualiza la tabla con --registrar)")
    return fallos


def fragmento(ops, lado):
    t = " ⟨…⟩ ".join(o[lado] for o in ops if o[lado])
    return (t[:150] + "…") if len(t) > 150 else (t or "—")


def registrar(tabla, res, tipos_manual):
    """Reescribe diferencias.json agrupando por pregunta y tipo; conserva las notas existentes."""
    notas = {(e["examen"], e["pregunta"], e["tipo"]): e.get("nota", "") for e in tabla["diferencias"]}
    nuevas, sin_tipo = [], []
    for r in res:
        grupos = {}
        for op in r["ops"]:
            t = tipos_manual.get((r["examen"], r["pregunta"], tuple(op))) or tipos_manual.get((r["examen"], r["pregunta"])) or clasificar(op, r["enunciado"])
            if t is None:
                sin_tipo.append((r["examen"], r["pregunta"], op))
                continue
            grupos.setdefault(t, []).append(op)
        for t, ops in grupos.items():
            nota = notas.get((r["examen"], r["pregunta"], t)) or NOTAS.get((r["examen"], r["pregunta"])) or NOTAS_TIPO.get(t, "")
            nuevas.append({"examen": r["examen"], "pregunta": r["pregunta"], "tipo": t, "nota": nota,
                           "oficial": fragmento(ops, 2), "app": fragmento(ops, 1), "ops": ops})
    if sin_tipo:
        for s in sin_tipo:
            print("SIN TIPO:", s)
        raise SystemExit("Hay diferencias sin tipo admitido: corrige los datos o clasifícalas en TIPOS_MANUAL.")
    for k, e in enumerate(nuevas, 1):
        e["id"] = f"DIF-{k:03d}"
    tabla["diferencias"] = [{k: e[k] for k in ("id", "examen", "pregunta", "tipo", "oficial", "app", "nota", "ops")} for e in nuevas]
    TABLA.write_text(json.dumps(tabla, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    escribir_md(tabla, res)


def escribir_md(tabla, res):
    from collections import Counter
    c = Counter(e["tipo"] for e in tabla["diferencias"])
    preguntas = {(e["examen"], e["pregunta"]) for e in tabla["diferencias"]}
    L = ["# Diferencias entre los enunciados oficiales y los de la app\n",
         "Norma (encargo SINMAC §2): los enunciados de los exámenes oficiales del Modo Tribunal son **literales** al PDF. "
         "Solo se admiten cuatro tipos de diferencia, que no se tocan:\n",
         "- **forma:** maquetación, saltos de línea, viñetas, numeración (tablas copiadas en línea con «/», «|», «;» o «:», letras de apartado, cabeceras de las tablas de respuesta que se omiten);",
         "- **tipografía equivalente:** comillas, guiones, símbolos y unidades con el mismo valor (superíndices, «×», «°»);",
         "- **figura:** sustituida por la imagen o su descripción entre corchetes;",
         "- **texto protegido:** sustituido por un enlace (la remisión «Consultar el cuadernillo oficial»).\n",
         "Cualquier otra diferencia (palabra cambiada, añadida o quitada, número, puntuación que cambia el sentido o resumen) se corrige en los datos. "
         "Lo comprueba `tools/legal/comprobar_oficiales.py`, que falla si aparece una diferencia que no esté en `tools/legal/diferencias.json` con un tipo admitido. "
         "Esta tabla se genera desde ese archivo (`--registrar`); no se edita a mano.\n",
         "**Referencia:** `docs/examenes/texto/*.txt` (capa de texto del PDF o, en los cuadernillos de 2026, OCR), sin tocar. "
         "Las erratas del OCR que se corrigen antes de comparar están en la sección final y se han verificado en la imagen de la página del PDF oficial.\n",
         f"**Resumen:** {len(tabla['diferencias'])} diferencias en {len(preguntas)} preguntas de 139: "
         + ", ".join(f"{n} de {t}" for t, n in c.most_common()) + ".\n",
         "**Relación con el registro anterior:** el cotejo de la fase 07 (`scripts/comprobar_derechos.py`, CORRECCIONES_OCR.md §7) daba 45 enunciados no literales, "
         "más 6 diferencias de maquetación anotadas aparte (51 en total). Este comprobador compara por palabras y signos (no por caracteres) y separa los tipos: "
         f"quedan {len(preguntas)} enunciados no literales con {len(tabla['diferencias'])} diferencias admitidas; {len(tabla['corregidas'])} diferencias que no eran de un tipo admitido se han corregido en los datos "
         f"(sección «Diferencias corregidas»), y {len(tabla['correcciones_referencia'])} erratas del OCR del texto de referencia se corrigen antes de comparar (2026 O L6 deja así de contar como no literal).\n",
         "| Id | Examen | Pregunta | Tipo | Texto oficial (fragmento) | Texto de la app (fragmento) | Nota |",
         "|---|---|---|---|---|---|---|"]
    for e in tabla["diferencias"]:
        def esc(s):
            return s.replace("|", "\\|").replace("\n", " ")
        L.append(f"| {e['id']} | {e['examen']} | {e['pregunta']} | {e['tipo']} | {esc(e['oficial'])} | {esc(e['app'])} | {esc(e.get('nota', ''))} |")
    L.append("\nLos fragmentos se muestran como los compara el script: palabras y signos separados por un espacio (así no cuentan los saltos de línea ni el sangrado). «⟨…⟩» separa trozos no contiguos; «—» es «nada».\n")
    L.append("## Correcciones del texto de referencia (errores del OCR)\n")
    L.append("| Examen | Texto extraído | En el PDF | Verificación |")
    L.append("|---|---|---|---|")
    for c in tabla["correcciones_referencia"]:
        L.append(f"| {c['examen']} | «{c['texto_extraido']}» | «{c['pdf']}» | {c['verificado']} |")
    if tabla.get("corregidas"):
        L.append("\n## Diferencias corregidas en los datos (encargo SINMAC, 01/12/2026)\n")
        L.append("| Examen | Pregunta | Antes (app) | Ahora (literal al PDF) | Motivo |")
        L.append("|---|---|---|---|---|")
        for c in tabla["corregidas"]:
            L.append(f"| {c['examen']} | {c['pregunta']} | {c['antes'].replace('|', chr(92) + '|')} | {c['ahora'].replace('|', chr(92) + '|')} | {c['motivo']} |")
    if tabla.get("solo_consulta") is not None:
        L.append("\n**Preguntas marcadas «solo consulta»:** " + (", ".join(tabla["solo_consulta"]) or "ninguna: dejar el texto literal no rompe ningún ítem de juego (los exámenes oficiales solo se usan en el Modo Tribunal, con autoevaluación).") + "\n")
    if tabla.get("verificar_en_mac") is not None:
        L.append("**Pendientes de verificar en el Mac:** " + (", ".join(tabla["verificar_en_mac"]) or "ninguna: los PDF están en el repositorio y las dudas se resolvieron con la imagen de la página.") + "\n")
    MD.write_text("\n".join(L) + "\n", encoding="utf-8")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--listar", action="store_true")
    ap.add_argument("--registrar", action="store_true")
    a = ap.parse_args()
    tabla, res = diferencias()
    if a.listar:
        for r in res:
            for op in r["ops"]:
                print(f"{r['examen']} {r['pregunta']} [{clasificar(op, r['enunciado'])}] {op}")
        return 0
    if a.registrar:
        registrar(tabla, res, TIPOS_MANUAL)
        tabla, res = diferencias()
    fallos = comprobar(tabla, res)
    for f in fallos:
        print("FALLO:", f)
    n = sum(len(r["ops"]) for r in res)
    print(f"{len(res)} enunciados no literales, {len(tabla['diferencias'])} diferencias registradas ({n} operaciones); {len(fallos)} fallos.")
    return 1 if fallos else 0


# Clasificación manual (revisada a mano el 01/12/2026) de las diferencias que la regla automática no
# reconoce: (examen, pregunta) → tipo para toda la pregunta, o (examen, pregunta, op) → tipo.
_TABLA = "forma"
TIPOS_MANUAL = {
    ("2019_aplazada", "M6"): _TABLA,       # columnas de «relacione con flechas» copiadas como dos listas
    ("2019_ordinaria", "L3"): "texto protegido",  # los versos citados se sustituyen por la remisión; las opciones van igual
    ("2019_ordinaria", "M1"): "figura",    # operaciones con fracciones en imagen, transcritas (verificado en la imagen, pág. 7)
    ("2019_ordinaria", "M6"): _TABLA,
    ("2019_ordinaria", "M7"): _TABLA,      # filas de la tabla de respuesta (nombres ya en el enunciado) omitidas
    ("2022_ordinaria", "L9"): _TABLA,      # opciones a.1/a.2… a dos columnas, copiadas en orden
    ("2022_ordinaria", "M7"): _TABLA,      # tabla de dos bloques en línea; cabecera de la tabla de respuesta omitida
    ("2024_ordinaria", "L6"): _TABLA,      # cabecera de la tabla de respuesta omitida
    ("2024_ordinaria", "L8"): _TABLA,
    ("2024_ordinaria", "L9"): _TABLA,
    ("2024_ordinaria", "M2"): "figura",    # operación combinada en imagen, transcrita (verificado en la imagen, pág. 9)
    ("2024_ordinaria", "M7"): _TABLA,      # letras a) b) en columna aparte
    ("2024_ordinaria", "M8"): _TABLA,
    ("2024_ordinaria", "M9"): _TABLA,
    ("2026_aplazada", "L8"): _TABLA,
    ("2026_aplazada", "M6"): _TABLA,
    # 2026 O: tablas con el orden de lectura del OCR revuelto; el contenido se ha cotejado en la imagen
    # de la página del PDF (págs. 5, 7, 9, 12, 13, 15 y 16) el 01/12/2026.
    ("2026_ordinaria", "L4"): _TABLA, ("2026_ordinaria", "L7"): _TABLA, ("2026_ordinaria", "L9"): _TABLA,
    ("2026_ordinaria", "M4"): _TABLA, ("2026_ordinaria", "M5"): _TABLA, ("2026_ordinaria", "M8"): _TABLA,
    ("2026_ordinaria", "M9"): _TABLA, ("2026_ordinaria", "M10"): _TABLA,
}

NOTAS_TIPO = {
    "forma": "Separadores de la tabla o de la lista copiada en línea",
    "tipografía equivalente": "Superíndices que la capa de texto pierde (10³, 2², cm³)",
    "figura": "Figura descrita entre corchetes",
    "texto protegido": "Cita sustituida por la remisión al cuadernillo oficial",
}
NOTAS = {
    ("2019_aplazada", "M6"): "Columnas de «relacione con flechas» copiadas como dos listas separadas por «·»",
    ("2019_ordinaria", "L3"): "Los versos citados se sustituyen por la remisión; las opciones, literales y en su orden",
    ("2019_ordinaria", "M1"): "Operaciones con fracciones en imagen, transcritas (imagen de la pág. 7)",
    ("2019_ordinaria", "M6"): "Tabla «Resultados» en línea; cabecera de la tabla de respuesta omitida",
    ("2019_ordinaria", "M7"): "Tabla de respuesta en línea; sus filas (los nombres) ya están en el enunciado",
    ("2022_ordinaria", "L9"): "Opciones maquetadas a dos columnas, copiadas en orden",
    ("2022_ordinaria", "M7"): "Tabla de dos bloques en línea; cabecera de la tabla de respuesta omitida",
    ("2024_ordinaria", "L6"): "Cabecera de la tabla de respuesta omitida; la columna, en una línea con comas",
    ("2024_ordinaria", "L8"): "Cabecera de la tabla de respuesta omitida",
    ("2024_ordinaria", "L9"): "Cabecera de la tabla de respuesta omitida; la columna, en una línea con comas",
    ("2024_ordinaria", "M2"): "Operación combinada en imagen, transcrita (imagen de la pág. 9)",
    ("2024_ordinaria", "M7"): "Letras a) y b) en una columna aparte en el PDF",
    ("2024_ordinaria", "M8"): "Cabecera de la tabla de respuesta omitida",
    ("2024_ordinaria", "M9"): "Letras a) y b) en una columna aparte en el PDF",
    ("2026_ordinaria", "L4"): "Tabla; el OCR desordena la cabecera (imagen de la pág. 5)",
    ("2026_ordinaria", "L7"): "Tabla; el OCR desordena la cabecera (imagen de la pág. 7)",
    ("2026_ordinaria", "L9"): "Tabla a dos bloques; el OCR desordena las celdas (imagen de la pág. 9)",
    ("2026_ordinaria", "M4"): "Tabla en línea; el OCR desordena las celdas (imagen de la pág. 12)",
    ("2026_ordinaria", "M5"): "Tabla en línea; el OCR desordena las celdas (imagen de la pág. 13)",
    ("2026_ordinaria", "M8"): "Tabla en línea; el OCR pierde la columna «3» y desordena (imagen de la pág. 15)",
    ("2026_ordinaria", "M9"): "Tabla en línea; el OCR desordena las celdas (imagen de la pág. 15)",
    ("2026_ordinaria", "M10"): "Tabla en línea; columna de respuesta omitida (imagen de la pág. 16)",
}

if __name__ == "__main__":
    sys.exit(main())
