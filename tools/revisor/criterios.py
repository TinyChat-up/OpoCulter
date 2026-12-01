"""Criterios del revisor de preguntas (encargo SINMAC §1.3). Funciones puras sobre ítems normalizados.

Un ítem normalizado es un dict con: id, plantilla, tipo, competencia, nivel, peldano, semilla, mecanica,
patron, enunciado, opciones (textos visibles entre los que se elige), correcta (texto de la respuesta),
posicion (índice de la correcta en elección, o None), distractores [{texto, error, feedback}],
pistas, explicacion, pasos [{frase, resultado, porque}], ejemplo (bool), clave, origen, textoRef,
textos (todos los textos visibles), fichas (nº de piezas que se manipulan).

Solo biblioteca estándar.
"""
import json
import math
import re
import unicodedata
from collections import Counter, defaultdict

VERDE, AMBAR, ROJO = "verde", "ámbar", "rojo"
ORDEN = {VERDE: 0, AMBAR: 1, ROJO: 2}


def peor(*colores):
    return max(colores, key=lambda c: ORDEN[c]) if colores else VERDE


# ---------------------------------------------------------------------------------------------
# Normalización del volcado
# ---------------------------------------------------------------------------------------------

def _con_tilde(palabra, indice):
    tildes = {"a": "á", "e": "é", "i": "í", "o": "ó", "u": "ú"}
    letras = list(palabra)
    if indice is not None and 0 <= indice < len(letras) and letras[indice] in tildes:
        letras[indice] = tildes[letras[indice]]
    return "".join(letras)


def _textos_payload(v, etiqueta=None, salida=None):
    """Cadenas visibles del payload (con letras no ASCII o espacios; no los ids)."""
    if salida is None:
        salida = []
    if isinstance(v, str):
        if " " in v or any(c.isalpha() and not c.isascii() for c in v):
            if etiqueta == "plantilla":
                v = re.sub(r"\{[A-Za-z0-9_]+\}", "___", v)
            if etiqueta not in ("simbolo", "estrategia"):
                salida.append(v)
    elif isinstance(v, dict):
        for k, x in v.items():
            _textos_payload(x, k, salida)
    elif isinstance(v, list):
        for x in v:
            _textos_payload(x, etiqueta, salida)
    return salida


def normalizar(o):
    """Línea del volcado (exportador Swift) → ítem normalizado."""
    it = o["item"]
    p = it.get("payload", {})
    mec = o.get("mecanica") or it.get("mecanica")
    errores = {e.get("respuesta"): e for e in it.get("erroresHabituales", [])}
    opciones, correcta, posicion, distractores, fichas = [], "", None, [], 0

    def d(texto, clave):
        e = errores.get(clave, {})
        return {"texto": texto, "error": e.get("error"), "feedback": e.get("feedback", "")}

    if mec == "eleccion":
        ops = p.get("opciones", [])
        opciones = [x["texto"] for x in ops]
        for i, x in enumerate(ops):
            if x["id"] == p.get("correcta"):
                correcta, posicion = x["texto"], i
            else:
                distractores.append(d(x["texto"], x["id"]))
        fichas = len(ops)
    elif mec == "verdaderoFalso":
        opciones = ["Verdadero", "Falso"]
        v = p.get("esVerdadera")
        correcta, posicion = ("Verdadero", 0) if v else ("Falso", 1)
        distractores.append(d("Falso" if v else "Verdadero", "falso" if v else "verdadero"))
        fichas = 2
    elif mec == "numerico":
        correcta = p.get("respuesta", "") + (" " + p["unidad"] if p.get("unidad") else "")
        distractores = [{"texto": e.get("respuesta", ""), "error": e.get("error"), "feedback": e.get("feedback", "")}
                        for e in it.get("erroresHabituales", [])]
    elif mec == "colocarTilde":
        correcta = _con_tilde(p.get("palabra", ""), p.get("indiceTilde"))
        distractores = [{"texto": e.get("respuesta", ""), "error": e.get("error"), "feedback": e.get("feedback", "")}
                        for e in it.get("erroresHabituales", [])]
        fichas = len(p.get("palabra", ""))
    elif mec == "marcarTexto":
        tokens = p.get("tokens", [])
        opciones = [t["texto"] for t in tokens]
        ok = set(p.get("correctos", []))
        correcta = " ".join(t["texto"] for t in tokens if t["id"] in ok)
        distractores = [d(t["texto"], t["id"]) for t in tokens if t["id"] not in ok and t["id"] in errores]
        idx = [i for i, t in enumerate(tokens) if t["id"] in ok]
        posicion = idx[0] if len(idx) == 1 else None
        fichas = len(tokens)
    elif mec == "ordenar":
        por_id = {f["id"]: f["texto"] for f in p.get("fichas", [])}
        opciones = [f["texto"] for f in p.get("fichas", [])]
        correcta = " < ".join(por_id.get(i, "?") for i in p.get("ordenCorrecto", []))
        fichas = len(opciones)
    elif mec == "emparejar":
        izq = {x["id"]: x["texto"] for x in p.get("izquierda", [])}
        der = {x["id"]: x["texto"] for x in p.get("derecha", [])}
        correcta = " | ".join(sorted(f"{izq.get(a, '?')} → {der.get(b, '?')}" for a, b in p.get("pares", [])))
        opciones = list(izq.values()) + list(der.values())
        fichas = len(izq) + len(der)
    elif mec == "clasificar":
        cats = {c["id"]: c["nombre"] for c in p.get("categorias", [])}
        correcta = " | ".join(sorted(f"{f['texto']} → {cats.get(f['categoria'], '?')}" for f in p.get("fichas", [])))
        opciones = [f["texto"] for f in p.get("fichas", [])]
        fichas = len(opciones)
    elif mec == "ruedas":
        correcta = " | ".join(f"{r['nombre']}: {r['correcta']}" for r in p.get("ruedas", []))
        opciones = [o for r in p.get("ruedas", []) for o in r.get("opciones", [])]
        fichas = len(p.get("ruedas", []))
    elif mec == "construir":
        piezas = {x["id"]: x["texto"] for x in p.get("piezas", [])}
        t = p.get("plantilla", "")
        for h in p.get("huecos", []):
            t = t.replace("{" + h["id"] + "}", piezas.get(h["correcta"], "?"))
        correcta = t
        opciones = list(piezas.values())
        fichas = len(p.get("huecos", []))
    elif mec == "editor":
        correcta = " | ".join(f["correcta"] for f in p.get("faltas", []))
        opciones = [t["texto"] for t in p.get("tokens", [])]
        fichas = len(opciones)
    elif mec in ("rayosX", "segmentar"):
        esq = p.get("esquema", p)
        toks = {t["id"]: t["texto"] for t in esq.get("tokens", [])}
        etq = {e["id"]: e["nombre"] for e in esq.get("etiquetas", [])}
        correcta = " | ".join(f"{etq.get(s['etiqueta'], s['etiqueta'])}: {toks.get(s['desde'], '?')}…{toks.get(s['hasta'], '?')}"
                              for s in esq.get("segmentos", []))
        opciones = list(toks.values())
        fichas = len(esq.get("segmentos", []))
    elif mec == "frecuencias":
        correcta = " | ".join(f"{c['id']}={c['valor']}" for c in p.get("celdas", []) if not c.get("dada"))
        fichas = sum(1 for c in p.get("celdas", []) if not c.get("dada"))
        preg = p.get("pregunta") or {}
        if preg.get("valor") is not None:
            # Pregunta sobre el gráfico (niveles altos): la respuesta es su valor; los erróneos, sus distractores.
            correcta = (correcta + " | " if correcta else "") + f"{preg['valor']} {preg.get('unidad') or ''}".strip()
            fichas = max(fichas, 1)
            distractores = [{"texto": v, "error": errores.get(k, {}).get("error"), "feedback": errores.get(k, {}).get("feedback", "")}
                            for k, v in (preg.get("erroneos") or {}).items()]
    elif mec == "figuraArea":
        correcta = str(p.get("resultado") or p.get("area") or "")
        if not correcta:
            m = re.search(r"=\s*([\d.,]+)\s*(?:[a-z]+²)?\.?\s*$", it.get("explicacion", "").split(".")[0] + ".")
            correcta = m.group(1) if m else ""
        fichas = 2
    elif mec == "figuraVolumen":
        correcta = f"{p.get('resultado', '')} {p.get('unidad', '')}".strip()
        fichas = len(p.get("campos", [])) + 1
        distractores = [{"texto": v, "error": errores.get(k, {}).get("error"), "feedback": errores.get(k, {}).get("feedback", "")}
                        for k, v in (p.get("erroneos") or {}).items()]
    elif mec == "evidencia":
        fr = {f["id"]: f["texto"] for f in p.get("fragmentos", [])}
        correcta = " / ".join(fr.get(i, "?") for i in p.get("aceptados", []))
        opciones = list(fr.values())
        fichas = 1
    elif mec == "recuerdo":
        correcta = p.get("modelo", "")
        fichas = 1
    elif mec == "fraccionBarras":
        correcta = p.get("objetivo", "")
        fichas = 2
    else:
        correcta = json.dumps(p, ensure_ascii=False, sort_keys=True)[:200]

    pasos = it.get("pasos") or []
    enunciado = it.get("enunciado", "")
    textos = [enunciado, it.get("explicacion", "")] + it.get("pistas", []) + [e.get("feedback", "") for e in it.get("erroresHabituales", [])]
    textos += [x for paso in pasos for x in (paso.get("frase", ""), paso.get("resultado", ""), paso.get("porque") or "")]
    textos += _textos_payload(p)
    return {
        "id": it.get("id"), "plantilla": o.get("plantilla") or f"estático:{it.get('competencia', '')}",
        "tipo": o.get("tipo"), "competencia": it.get("competencia"), "nivel": o.get("nivel"),
        "peldano": o.get("peldano", it.get("peldano")), "semilla": o.get("semilla"), "mecanica": mec,
        "patron": o.get("juego") or mec, "estado": o.get("estado"), "estatico": o.get("estatico", False),
        "enunciado": enunciado, "opciones": opciones, "correcta": correcta, "posicion": posicion,
        "distractores": distractores, "errores_habituales": it.get("erroresHabituales", []),
        "pistas": it.get("pistas", []), "explicacion": it.get("explicacion", ""),
        "pasos": pasos, "ejemplo": bool(pasos), "clave": it.get("claveGenerada") or it.get("id"),
        "origen": it.get("origen"), "textoRef": it.get("textoRef"), "textos": [t for t in textos if t],
        "fichas": fichas, "complejidad": o.get("complejidad"), "payload": p,
    }


# ---------------------------------------------------------------------------------------------
# Utilidades de texto
# ---------------------------------------------------------------------------------------------

RE_NUM = re.compile(r"(?<![\w])[-−]?\d+(?:[. ]\d{3})*(?:,\d+)?(?:/\d+)?")
RE_PALABRA = re.compile(r"[A-Za-zÁÉÍÓÚÜÑáéíóúüñ]+")


def sin_tildes(s):
    return "".join(c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn")


def valor_numerico(texto):
    """Valor de un texto numérico español («3,5», «1.250», «3/4», «-2», «12 cm»); None si no lo es."""
    t = texto.strip().replace("−", "-")
    t = re.sub(r"\s*(%|[a-zA-Zµ²³°ºª.]+)$", "", t).strip()
    if not t:
        return None
    m = re.fullmatch(r"(-?\d+)\s*/\s*(\d+)", t)
    if m:
        den = int(m.group(2))
        return int(m.group(1)) / den if den else None
    if re.fullmatch(r"-?\d{1,3}(\.\d{3})+(,\d+)?", t):
        t = t.replace(".", "")
    if re.fullmatch(r"-?\d+(,\d+)?", t):
        return float(t.replace(",", "."))
    return None


def unidad(texto):
    m = re.search(r"\d\s*([a-zA-Zµ²³%°]+[²³]?)\s*$", texto.strip())
    return m.group(1) if m else ""


def formato(texto):
    """Rasgos de formato de una opción: unidad, nº de decimales, fracción, mayúscula inicial."""
    t = texto.strip()
    dec = re.search(r",(\d+)", t)
    return (unidad(t), len(dec.group(1)) if dec else 0, "/" in t, t[:1].isupper())


# Reglas de texto (las del test RevisorTextos de la fase 07, más «sin cortes»).
REGLAS_TEXTO = [
    ("marcador sin rellenar", re.compile(r"\{\{|\}\}|\{(?!(roja|azul|verde|amarilla|oros|copas|espadas|bastos)\})[A-Za-z_][A-Za-z0-9_]*\}|%@|\bnil\b|Optional\(|\bnan\b|\binf\b|\bNaN\b"), ROJO),
    ("punto decimal", re.compile(r"(?<![\d.])\d+\.\d{1,2}(?![\d.º])|(?<![\d.])\d+\.\d{4,}"), AMBAR),
    ("doble espacio", re.compile(r"\S  +\S"), AMBAR),
    ("palabra en inglés", re.compile(r"\b(the|and|with|true|false|null|none|undefined|answer|question|wrong|hint|TODO|FIXME)\b"), AMBAR),
]
RE_HUECO = re.compile(r"\{h\d+\}")
# Palabras con las que no puede acabar un enunciado completo.
CORTE = {"de", "del", "la", "el", "los", "las", "un", "una", "y", "o", "que", "en", "a", "al", "con", "por", "para", "su", "sus", "se"}


def fallos_texto(texto, es_enunciado=False):
    """Lista de (tipo, color) de un texto visible."""
    t = RE_HUECO.sub("___", texto)
    fallos = [(n, c) for n, r, c in REGLAS_TEXTO if r.search(t)]
    if " " in t:
        if t.count("?") > t.count("¿"):
            fallos.append(("falta «¿»", AMBAR))
        if t.count("!") > t.count("¡"):
            fallos.append(("falta «¡»", AMBAR))
    if es_enunciado:
        s = t.rstrip()
        ultima = (RE_PALABRA.findall(s) or [""])[-1].lower()
        cola = s.split(":", 1)[1] if ":" in s else ""
        # Tras «:» va el dato (una expresión, un número romano, unas palabras sueltas): no lleva punto.
        tras_dos_puntos = bool(cola) and ("=" in cola or len(cola.split()) <= 3 or not RE_PALABRA.search(re.sub(r"\b[a-zA-Z]\b|cm|dm|km|mm|m", "", cola)))
        expresion = "=" in s.rsplit(":", 1)[-1] if ":" in s else False
        if s and (s[-1] in ",;" or (s[-1].isalpha() and ultima in CORTE and not expresion)):
            fallos.append(("enunciado cortado", ROJO))
        elif s and s[-1] not in ".?!:»)…\"”=]" and not s.endswith("___") and not tras_dos_puntos and not s[-1].isdigit():
            fallos.append(("enunciado sin signo de cierre", AMBAR))
        if s.count("«") != s.count("»") or s.count("(") != s.count(")"):
            fallos.append(("comillas o paréntesis sin cerrar", ROJO))
    return fallos


# ---------------------------------------------------------------------------------------------
# A. Validez
# ---------------------------------------------------------------------------------------------

def problemas_validez(item, ids_errores):
    """(tipo, color, detalle) del ítem para A1–A3."""
    r = []
    mec = item["mecanica"]
    p = item["payload"]
    # A1: exactamente una correcta, que no se repite entre las opciones.
    if mec == "eleccion":
        ids = [x["id"] for x in p.get("opciones", [])]
        n_ok = ids.count(p.get("correcta"))
        if n_ok != 1:
            r.append(("A1 correcta ausente o repetida", ROJO, f"{n_ok} opciones con el id correcto"))
        textos = [x["texto"].strip() for x in p.get("opciones", [])]
        if textos.count(item["correcta"].strip()) > 1:
            r.append(("A1 dos respuestas correctas", ROJO, f"«{item['correcta']}» aparece {textos.count(item['correcta'].strip())} veces"))
        elif len(set(textos)) < len(textos):
            r.append(("A1 opciones repetidas", ROJO, ", ".join(textos)))
        vc = valor_numerico(item["correcta"])
        if vc is not None:
            for dd in item["distractores"]:
                vd = valor_numerico(dd["texto"])
                if vd is not None and abs(vd - vc) < 1e-9 and unidad(dd["texto"]) == unidad(item["correcta"]):
                    r.append(("A1 dos respuestas correctas", ROJO, f"«{dd['texto']}» vale lo mismo que «{item['correcta']}»"))
    elif mec == "numerico":
        vc = valor_numerico(p.get("respuesta", ""))
        for dd in item["distractores"]:
            vd = valor_numerico(dd["texto"])
            if dd["texto"].strip() == p.get("respuesta", "").strip() or (vc is not None and vd is not None and abs(vd - vc) < 1e-9):
                r.append(("A1 distractor igual a la correcta", ROJO, f"«{dd['texto']}» marcado como error y es la respuesta"))
    elif mec == "ruedas":
        for rr in p.get("ruedas", []):
            if rr.get("opciones", []).count(rr.get("correcta")) != 1:
                r.append(("A1 correcta ausente o repetida", ROJO, f"rueda {rr.get('nombre')}"))
    elif mec == "construir":
        piezas = p.get("piezas", [])
        textos = Counter(x["texto"] for x in piezas)
        usadas = Counter(h["correcta"] for h in p.get("huecos", []))
        por_id = {x["id"]: x["texto"] for x in piezas}
        for h in p.get("huecos", []):
            t = por_id.get(h["correcta"])
            if t is None:
                r.append(("A1 correcta ausente o repetida", ROJO, f"hueco {h['id']} sin pieza"))
            elif textos[t] > sum(n for pid, n in usadas.items() if por_id.get(pid) == t):
                r.append(("A1 dos respuestas correctas", ROJO, f"pieza «{t}» repetida: dos piezas iguales y solo una vale"))
    elif mec == "ordenar":
        textos = [x["texto"] for x in p.get("fichas", [])]
        if len(set(textos)) < len(textos):
            r.append(("A1 orden ambiguo", ROJO, "fichas iguales: hay más de un orden correcto"))
    # A2: enunciado completo; resto de textos visibles.
    for n, c in fallos_texto(item["enunciado"], es_enunciado=True):
        r.append(("A2 " + n, c, item["enunciado"][:140]))
    for t in item["textos"][1:]:
        for n, c in fallos_texto(t):
            r.append(("A2 " + n + " (texto visible)", c, t[:140]))
    # A3: cada distractor con su error típico, que existe en errores.json.
    if mec == "eleccion":
        for dd in item["distractores"]:
            if not dd["error"]:
                r.append(("A3 distractor sin error típico", AMBAR, f"«{dd['texto']}»"))
    for e in item["errores_habituales"]:
        if e.get("error") and e["error"] not in ids_errores:
            r.append(("A3 error inexistente en errores.json", ROJO, e["error"]))
    return r


# ---------------------------------------------------------------------------------------------
# B. Repeticiones
# ---------------------------------------------------------------------------------------------

def huella_visible(item):
    """Lo que ve el usuario: enunciado + opciones/fichas + respuesta (para duplicados exactos)."""
    return item["enunciado"] + " ‖ " + " · ".join(sorted(item["opciones"])) + " ‖ " + item["correcta"]


def esqueleto(item, vocabulario=frozenset(), nombres=frozenset()):
    """Enunciado y opciones con números → N, nombres propios → NOMBRE, palabras de los bancos y lo
    citado entre «» → P. Dos ítems con el mismo esqueleto son casi duplicados."""
    def tapar(t):
        t = re.sub(r"«[^»]*»", lambda m: "«" + " ".join("P" for _ in RE_PALABRA.findall(m.group(0))) + "»", t)
        t = RE_NUM.sub("N", t)

        def palabra(m):
            w = m.group(0)
            if w in nombres:
                return "NOMBRE"
            if w.lower() in vocabulario:
                return "P"
            return w
        return RE_PALABRA.sub(palabra, t)
    ops = sorted(tapar(o) for o in item["opciones"])
    return tapar(item["enunciado"]) + " ‖ " + item["mecanica"] + " ‖ " + " · ".join(ops) + forma_payload(item)


def forma_payload(item):
    """Forma de lo que se ve aparte del texto en las mecánicas de figura y tabla (sin los números):
    cortes y estrategias de un área, sólidos de un volumen, categorías y columnas de una tabla."""
    p, m = item["payload"], item["mecanica"]
    if m == "figuraArea":
        return " ‖ área " + ",".join(sorted(f"{d.get('estrategia')}{len(d.get('partes', []))}" for d in p.get("descomposiciones", []))) + f" c{len(p.get('cortes', []))}"
    if m == "figuraVolumen":
        return " ‖ volumen " + ",".join(s.get("forma", "?") for s in p.get("solidos", [])) + f" campos{len(p.get('campos', []))}"
    if m == "frecuencias":
        preg = RE_NUM.sub("N", re.sub(r"«[^»]*»", "«P»", (p.get("pregunta") or {}).get("texto", "")))
        return (" ‖ tabla " + ",".join(c.get("titulo", "") for c in p.get("columnas", [])) + f" cat{len(p.get('categorias', []))}"
                + f" dadas{sum(1 for c in p.get('celdas', []) if c.get('dada'))} {p.get('grafico', '')} {preg}")
    if m == "fraccionBarras":
        return " ‖ barra " + str(p.get("modo"))
    return ""


def diversidad(items, vocabulario=frozenset(), nombres=frozenset()):
    if not items:
        return 1.0
    return len({esqueleto(i, vocabulario, nombres) for i in items}) / len(items)


def color_menor(valor, ambar, rojo):
    return ROJO if valor < rojo else (AMBAR if valor < ambar else VERDE)


def reparto_respuestas(items, u):
    """Fracción de la respuesta correcta más repetida y su límite (15 %, o 1,5/k si las respuestas
    salen de un conjunto cerrado de k valores, como agudo/llano/esdrújulo)."""
    if not items:
        return 0.0, u["ambar_mayor_que"], ""
    c = Counter(i["correcta"] for i in items)
    resp, n = c.most_common(1)[0]
    frac = n / len(items)
    todas_opciones = Counter(o for i in items for o in i["opciones"])
    cerrado = 0 < len(todas_opciones) <= 6 and all(len(i["opciones"]) >= 2 for i in items)
    k = len(todas_opciones) if cerrado else (2 if items[0]["mecanica"] in ("verdaderoFalso", "colocarTilde") and len(c) <= 2 else 0)
    limite = max(u["ambar_mayor_que"], u["margen_conjunto_cerrado"] / k) if k else u["ambar_mayor_que"]
    return frac, limite, resp


def reparto_posiciones(items, u):
    """Fracción de la posición más frecuente de la correcta en elección y su límite."""
    pos = [(i["posicion"], len(i["opciones"])) for i in items if i["mecanica"] == "eleccion" and i["posicion"] is not None]
    if len(pos) < 20:
        return None, None, None
    c = Counter(p for p, _ in pos)
    p, n = c.most_common(1)[0]
    k = round(sum(k for _, k in pos) / len(pos)) or 1
    limite = max(u["ambar_mayor_que"], 1 / k + u["margen_sobre_azar"])
    return n / len(pos), limite, p


def entrada_banco(item, marco=frozenset()):
    """Entrada de banco de un ítem: el origen, el texto base, la palabra (tilde) o lo primero citado
    entre «» en el enunciado que no sea del marco de la plantilla (p. ej. «Sin tilde»)."""
    if item.get("origen"):
        return "origen:" + item["origen"]
    if item.get("textoRef"):
        return "texto:" + item["textoRef"]
    if item["mecanica"] == "colocarTilde":
        return "palabra:" + item["payload"].get("palabra", "")
    for c in re.findall(r"«([^»]+)»", item["enunciado"]):
        if c not in marco:
            return "cita:" + sin_tildes(c.lower())
    return None


def marco_citas(items):
    """Citas «…» que salen en más de la mitad de los ítems: son del marco de la plantilla, no del banco."""
    c = Counter(x for i in items for x in set(re.findall(r"«([^»]+)»", i["enunciado"])))
    return frozenset(x for x, n in c.items() if n > len(items) / 2)


def rondas_con_repeticion(items, tamano):
    """Simula rondas de `tamano` ítems como las monta la app (semillas seguidas sin repetir clave,
    MotorGeneradores.variantes) y cuenta las que repiten una entrada de banco."""
    por_semilla = sorted(items, key=lambda i: i["semilla"] if i["semilla"] is not None else 0)
    marco = marco_citas(items)
    rondas, malas, ejemplo = 0, 0, None
    k = 0
    while k + tamano <= len(por_semilla):
        vistas, ronda = set(), []
        j = k
        while len(ronda) < tamano and j < len(por_semilla):
            if por_semilla[j]["clave"] not in vistas:
                vistas.add(por_semilla[j]["clave"])
                ronda.append(por_semilla[j])
            j += 1
        k += tamano
        if len(ronda) < tamano:
            break
        rondas += 1
        entradas = [entrada_banco(i, marco) for i in ronda]
        c = Counter(e for e in entradas if e)
        rep = [e for e, n in c.items() if n > 1]
        if rep:
            malas += 1
            ejemplo = ejemplo or (rep[0], [i["id"] for i in ronda if entrada_banco(i, marco) == rep[0]][:2])
    return rondas, malas, ejemplo


# ---------------------------------------------------------------------------------------------
# C. Utilidad para el examen
# ---------------------------------------------------------------------------------------------

def pistas_superficiales(items):
    """Fracciones de ítems de elección (≥ 3 opciones) en los que la correcta: es la más larga
    (estrictamente), es la única con un formato distinto, o es la única que comparte palabras
    con el enunciado."""
    el = [i for i in items if i["mecanica"] == "eleccion" and len(i["opciones"]) >= 3 and i["posicion"] is not None]
    if len(el) < 20:
        return None
    larga = formato_unico = palabras = 0
    ej = {}
    for i in el:
        c = i["correcta"]
        otros = [o for k, o in enumerate(i["opciones"]) if k != i["posicion"]]
        if all(len(c) > len(o) for o in otros):
            larga += 1
            ej.setdefault("larga", i)
        fc, fo = formato(c), [formato(o) for o in otros]
        if len(set(fo)) == 1 and fo[0] != fc:
            formato_unico += 1
            ej.setdefault("formato", i)
        enun = {sin_tildes(w.lower()) for w in RE_PALABRA.findall(i["enunciado"]) if len(w) > 3}
        pc = {sin_tildes(w.lower()) for w in RE_PALABRA.findall(c) if len(w) > 3} & enun
        po = [{sin_tildes(w.lower()) for w in RE_PALABRA.findall(o) if len(w) > 3} & enun for o in otros]
        if pc - set().union(*po):
            palabras += 1
            ej.setdefault("palabras", i)
    n = len(el)
    return {"n": n, "larga": larga / n, "formato": formato_unico / n, "palabras": palabras / n, "ejemplos": ej}


def rasgos_numericos(texto):
    nums = [m.group(0) for m in RE_NUM.finditer(texto)]
    cifras = [len(re.sub(r"\D", "", x.split(",")[0].split("/")[0])) for x in nums]
    return {"max_cifras": max(cifras) if cifras else 0, "decimales": any("," in x for x in nums),
            "fracciones": any("/" in x for x in nums), "n": len(nums)}


# ---------------------------------------------------------------------------------------------
# D. Progresión de dificultad
# ---------------------------------------------------------------------------------------------

RE_OP = re.compile(r"[+×÷·:^²³]|(?<=\s)[-−/](?=\s)|[\(\[\{]")


def medida_dificultad(item):
    """Medida simple: pasos/operaciones, cifras de los números, decimales, longitud del enunciado y
    número de opciones o piezas."""
    texto = item["enunciado"] + " " + " ".join(item["opciones"])
    rn = rasgos_numericos(texto)
    ops = len(RE_OP.findall(texto))
    pasos = len(item["pasos"])
    palabras = len(RE_PALABRA.findall(item["enunciado"]))
    return (1.0 * max(pasos, ops) + 0.4 * rn["max_cifras"] + 1.0 * rn["decimales"] + 1.0 * rn["fracciones"]
            + 0.05 * palabras + 0.3 * max(len(item["opciones"]), item["fichas"]))


def progresion(medias, tolerancia, subida_minima):
    """(no_decrece, sube, peor_bajada): `medias` es {nivel: media}."""
    niveles = sorted(medias)
    if len(niveles) < 2:
        return True, False, None
    bajadas = []
    for a, b in zip(niveles, niveles[1:]):
        ref = max(abs(medias[a]), 1e-9)
        if medias[b] < medias[a] - tolerancia * ref:
            bajadas.append((a, b, medias[a], medias[b]))
    primero, ultimo = medias[niveles[0]], medias[niveles[-1]]
    sube = ultimo > primero * (1 + subida_minima) if primero > 0 else ultimo > primero
    peor_bajada = min(bajadas, key=lambda x: x[3] - x[2]) if bajadas else None
    return not bajadas, sube, peor_bajada


# ---------------------------------------------------------------------------------------------
# E. Andamiaje
# ---------------------------------------------------------------------------------------------

def respuesta_literal(item):
    """Texto de la respuesta que no debe aparecer en la última pista (None si no se puede comparar)."""
    mec = item["mecanica"]
    if mec in ("eleccion", "numerico", "colocarTilde", "verdaderoFalso", "fraccionBarras", "construir"):
        return item["correcta"].strip()
    if mec == "marcarTexto":
        return item["correcta"].strip()
    if mec == "editor":
        return item["correcta"].split(" | ")[0].strip()
    return None


def pista_regala(item, longitud_minima=2):
    """La última pista contiene la respuesta literal (palabra o número completo)."""
    if not item["pistas"]:
        return False
    r = respuesta_literal(item)
    if not r or len(r) < longitud_minima or r in ("Verdadero", "Falso"):
        return False
    if valor_numerico(r) is not None and len(re.sub(r"\D", "", r)) < 2:
        return False
    ultima = item["pistas"][-1]
    patron = r"(?<![\w,.])" + re.escape(r) + r"(?![\w]|,\d)"
    return re.search(patron, ultima, flags=re.IGNORECASE) is not None


def concrecion(pista, item):
    """Medida de lo concreta que es una pista: números y palabras del enunciado que repite."""
    enun = {w.lower() for w in RE_PALABRA.findall(item["enunciado"]) if len(w) > 3} | set(RE_NUM.findall(item["enunciado"]))
    toks = {w.lower() for w in RE_PALABRA.findall(pista) if len(w) > 3} | set(RE_NUM.findall(pista))
    return len(toks & enun)


def pistas_graduadas(item):
    """None si hay menos de 2 pistas; True si la concreción no baja de una pista a la siguiente."""
    if len(item["pistas"]) < 2:
        return None
    c = [concrecion(p, item) for p in item["pistas"]]
    return all(b >= a for a, b in zip(c, c[1:]))


def ayudas(item):
    """Ayudas disponibles en el ítem: pistas + ejemplo resuelto + mensajes por error."""
    return len(item["pistas"]) + (1 if item["ejemplo"] and item["peldano"] == 1 else 0) + (1 if item["errores_habituales"] else 0) * 0


# ---------------------------------------------------------------------------------------------
# F. Gamificación
# ---------------------------------------------------------------------------------------------

def segundos(item, u):
    """Tiempo estimado: lectura a `palabras_por_minuto` + pasos u operaciones + manipulación de piezas."""
    palabras = len(RE_PALABRA.findall(item["enunciado"] + " " + " ".join(item["opciones"])))
    texto = item["enunciado"] + " " + " ".join(item["opciones"])
    pasos = max(len(item["pasos"]), len(RE_OP.findall(texto)))
    return (u["segundos_base"] + palabras / u["palabras_por_minuto"] * 60 + pasos * u["segundos_por_paso"]
            + item["fichas"] * u["segundos_por_ficha"])


def percentil(valores, p):
    if not valores:
        return 0.0
    v = sorted(valores)
    k = min(len(v) - 1, max(0, math.ceil(p * len(v)) - 1))
    return v[k]


def rachas(secuencia):
    """Racha máxima de valores iguales seguidos y el valor."""
    mejor, actual, valor, prev = 0, 0, None, object()
    for x in secuencia:
        actual = actual + 1 if x == prev else 1
        prev = x
        if actual > mejor:
            mejor, valor = actual, x
    return mejor, valor


def sin_mensaje(item):
    """Opciones sin mensaje de respuesta: distractores de elección sin feedback y explicación vacía."""
    faltan = []
    if not item["explicacion"].strip():
        faltan.append("explicación vacía")
    if item["mecanica"] == "eleccion":
        faltan += [f"«{d['texto']}» sin mensaje" for d in item["distractores"] if not d["feedback"].strip()]
    return faltan
