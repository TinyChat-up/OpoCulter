#!/usr/bin/env python3
"""Revisor de preguntas (encargo SINMAC §1). Solo diagnostica: no cambia contenido.

Uso (desde la raíz del repositorio):
    python3 tools/revisor/revisar.py              # usa docs/revision/items.jsonl si existe
    python3 tools/revisor/revisar.py --exportar   # primero regenera el volcado con el motor Swift

Entradas: el volcado de ítems (tools/revisor/exportar.sh), las sesiones simuladas y los JSON de
Educulter/Content (plantillas, errores, equivalencias, exámenes oficiales, bancos, teoría, recuento).
Salidas: docs/revision/REVISOR_INFORME.md, docs/revision/revisor.json y docs/revision/MUESTRA_HUMANA.md.
"""
import argparse
import glob
import hashlib
import json
import os
import pathlib
import re
import subprocess
import sys
from collections import Counter, defaultdict

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import criterios as C  # noqa: E402

RAIZ = pathlib.Path(__file__).resolve().parent.parent.parent
CONTENIDO = RAIZ / "Educulter/Content"
REVISION = RAIZ / "docs/revision"
UMBRALES = pathlib.Path(__file__).resolve().parent / "umbrales.json"

# Generadores que sacan sus casos de una lista fija de los JSON (frases, glosario, textos…): su
# variedad se mide por cobertura del banco (encargo §1.3 B) y su dificultad con la regla de D-063/D-140.
BANCOS_FIJOS = {"fraseHueco", "tildeContexto", "literatura", "glosario", "recursos", "formacion",
                "evidenciaResumen", "editor", "lema", "palabrasVariables", "formasNoPersonales"}
NOMBRES_CRITERIO = {
    "A1": "Una sola respuesta correcta", "A2": "Enunciado completo y signos", "A3": "Distractores con error típico",
    "B1": "Duplicados exactos", "B2": "Diversidad de esqueletos / cobertura del banco", "B3": "Respuesta correcta repetida",
    "B4": "Posición de la correcta", "B5": "Banco repetido en una ronda de 10",
    "C2": "Pistas superficiales en la elección", "D": "Progresión de dificultad 1→6",
    "E2": "Ejemplo resuelto en el peldaño 1", "E3": "Pistas graduadas que no regalan la respuesta",
    "E5": "Explicación de cada error remite a su error típico", "E6": "Contrato de intento",
    "F1": "Tiempo estimado por ítem", "F3": "Mensaje para cada opción",
}


def cargar(p):
    return json.loads(pathlib.Path(p).read_text(encoding="utf-8"))


def lineas(ruta):
    with open(ruta, encoding="utf-8") as f:
        for l in f:
            if l.strip():
                yield json.loads(l)


# ---------------------------------------------------------------------------------------------
# Contexto: contenido estático
# ---------------------------------------------------------------------------------------------

def contexto():
    ctx = {}
    ctx["umbrales"] = cargar(UMBRALES)
    ctx["errores"] = {e["id"]: e for e in cargar(CONTENIDO / "errores.json")["errores"]}
    plantillas = {}
    for f in sorted(glob.glob(str(CONTENIDO / "plantillas/*.json"))):
        for t in cargar(f):
            plantillas[t["id"]] = t
    ctx["plantillas"] = plantillas
    eq = cargar(CONTENIDO / "tribunal/equivalencias.json")["preguntas"]
    ctx["equivalencias"] = eq
    ctx["plano"] = Counter(p["competencia"] for p in eq)
    ctx["en_equivalencias"] = {p["competencia"] for p in eq} | {c for p in eq for c in p.get("competenciaOriginal", [])}
    cat = cargar(CONTENIDO / "catalogo.json")
    comps = []
    for a in cat["areas"]:
        for b in a["bloques"]:
            for c in b["competencias"]:
                comps.append({"id": c["id"], "nombre": c["nombre"], "bloque": b["id"], "equivaleA": c.get("equivaleA")})
    ctx["competencias"] = comps
    ctx["nombre_competencia"] = {c["id"]: c["nombre"] for c in comps}
    # Exámenes oficiales: preguntas por competencia.
    oficiales = defaultdict(list)
    for f in sorted(glob.glob(str(CONTENIDO / "tribunal/20*.json"))):
        d = cargar(f)
        for q in d["preguntas"]:
            for c in q.get("competencias", []):
                oficiales[c].append({"examen": d["id"], "numero": q["numero"], "enunciado": q["enunciado"]})
    ctx["oficiales"] = oficiales
    # Vocabulario de los bancos y nombres propios (para los esqueletos).
    vocab = set()

    def palabras_de(v):
        if isinstance(v, str):
            vocab.update(w.lower() for w in C.RE_PALABRA.findall(v) if len(w) > 1)
        elif isinstance(v, dict):
            for x in v.values():
                palabras_de(x)
        elif isinstance(v, list):
            for x in v:
                palabras_de(x)
    for e in cargar(CONTENIDO / "lexico/palabras.json"):
        palabras_de(e.get("palabra", ""))
    palabras_de(cargar(CONTENIDO / "lexico/formas_verbales.json"))
    palabras_de(cargar(CONTENIDO / "gramatica/piezas.json"))
    palabras_de(cargar(CONTENIDO / "gramatica/verbos.json"))
    palabras_de([f.get("texto", "") for f in cargar(CONTENIDO / "gramatica/frases.json").get("frases", [])])
    palabras_de([t.get("termino", "") for t in cargar(CONTENIDO / "glosario.json").get("terminos", [])])
    lit = cargar(CONTENIDO / "literatura/literatura.json")
    palabras_de([a.get("nombre", "") for a in lit.get("autores", [])])
    palabras_de([o.get("titulo", "") for a in lit.get("autores", []) for o in a.get("obras", [])])
    # Palabras de marco que no deben taparse aunque estén en algún banco.
    marco = {"el", "la", "los", "las", "un", "una", "de", "del", "que", "y", "en", "a", "con", "por", "para", "se", "es"}
    ctx["vocabulario"] = frozenset(vocab - marco)
    nombres = set()
    ayudas = (RAIZ / "Educulter/Core/Content/Generadores/AyudasLote02.swift").read_text(encoding="utf-8")
    m = re.search(r"static let nombres = \[([^\]]+)\]", ayudas)
    if m:
        nombres.update(re.findall(r'"([^"]+)"', m.group(1)))
    ctx["nombres"] = frozenset(nombres)
    ctx["espacios"] = cargar(REVISION / "espacios.json") if (REVISION / "espacios.json").exists() else {}
    return ctx


# ---------------------------------------------------------------------------------------------
# Análisis de una plantilla
# ---------------------------------------------------------------------------------------------

def criterio(res, cid, color, valor, detalle, ejemplo=None):
    res["criterios"].append({"id": cid, "nombre": NOMBRES_CRITERIO.get(cid, cid), "color": color, "valor": valor,
                             "detalle": detalle, "ejemplo": ejemplo})


def ejemplo_de(item):
    if item is None:
        return None
    return {"id": item["id"], "enunciado": item["enunciado"][:220], "correcta": item["correcta"][:160],
            "opciones": [o[:80] for o in item["opciones"][:6]]}


def analizar(pid, items, ctx):
    u = ctx["umbrales"]
    meta = ctx["plantillas"].get(pid, {})
    tipo = items[0]["tipo"]
    estatico = items[0]["estatico"]
    res = {"plantilla": pid, "tipo": tipo, "competencia": items[0]["competencia"], "estado": items[0]["estado"],
           "mecanica": items[0]["mecanica"], "peldano": items[0]["peldano"], "estatico": estatico,
           "banco_fijo": tipo in BANCOS_FIJOS, "n_items": len(items), "criterios": [], "metricas": {}}
    por_nivel = defaultdict(list)
    for i in items:
        por_nivel[i["nivel"]].append(i)

    # A. Validez ----------------------------------------------------------------------------
    prob = defaultdict(list)
    for i in items:
        for t, col, det in C.problemas_validez(i, ctx["errores"]):
            prob[(t[:2], t, col)].append((i, det))
    for cid in ("A1", "A2", "A3"):
        grupo = {k: v for k, v in prob.items() if k[0] == cid}
        if not grupo:
            criterio(res, cid, C.VERDE, 0, "sin problemas")
            continue
        color = C.VERDE
        partes, ejemplo = [], None
        for (_, t, col), lista in sorted(grupo.items(), key=lambda kv: -C.ORDEN[kv[0][2]]):
            n = len({i["id"] for i, _ in lista})
            c = col
            if cid == "A3" and t.startswith("A3 distractor"):
                frac = n / len(items)
                c = C.ROJO if frac > u["A_validez"]["distractor_sin_error"]["rojo_si_fraccion"] else C.AMBAR
            color = C.peor(color, c)
            partes.append(f"{t[3:]}: {n} ítems")
            if ejemplo is None:
                ejemplo = dict(ejemplo_de(lista[0][0]), problema=lista[0][1])
        criterio(res, cid, color, sum(len(v) for v in grupo.values()), "; ".join(partes), ejemplo)
    res["errores_usados"] = sorted({e["error"] for i in items for e in i["errores_habituales"] if e.get("error")})

    # B. Repeticiones -----------------------------------------------------------------------
    b1 = {}
    for n, lista in por_nivel.items():
        vis = Counter(C.huella_visible(i) for i in lista)
        b1[n] = round(1 - len(vis) / len(lista), 3)
    res["metricas"]["duplicados_exactos_por_nivel"] = b1
    res["huellas"] = {hashlib.sha1(C.huella_visible(i).encode()).hexdigest()[:16]: i["id"] for i in items}

    ub = u["B_repeticiones"]
    if not estatico:
        if res["banco_fijo"]:
            esp = ctx["espacios"].get(pid, {})
            cob = {}
            for n, lista in por_nivel.items():
                tam = esp.get(str(n)) or 0
                distintas = len({i["clave"] for i in lista})
                cob[n] = round(distintas / min(tam, len(lista)), 3) if tam else round(distintas / len(lista), 3)
            peor_n = min(cob, key=cob.get)
            col = C.color_menor(cob[peor_n], ub["cobertura_banco_fijo"]["ambar_menor_que"], ub["cobertura_banco_fijo"]["rojo_menor_que"])
            res["metricas"]["cobertura_por_nivel"] = cob
            res["metricas"]["espacio_por_nivel"] = {int(k): v for k, v in esp.items()}
            criterio(res, "B2", col, cob[peor_n], f"cobertura del banco (claves distintas ÷ min(banco, ítems)); peor nivel {peor_n}: {cob[peor_n]:.2f}",
                     ejemplo_de(por_nivel[peor_n][0]))
        else:
            div = {n: round(C.diversidad(l, ctx["vocabulario"], ctx["nombres"]), 3) for n, l in por_nivel.items()}
            res["metricas"]["diversidad_por_nivel"] = div
            peor_n = min(div, key=div.get)
            ud = ub["diversidad_esqueletos"]
            col = C.color_menor(div[peor_n], ud["ambar_menor_que"], ud["rojo_menor_que"])
            esqs = Counter(C.esqueleto(i, ctx["vocabulario"], ctx["nombres"]) for i in por_nivel[peor_n])
            esq, rep = esqs.most_common(1)[0]
            ej = next(i for i in por_nivel[peor_n] if C.esqueleto(i, ctx["vocabulario"], ctx["nombres"]) == esq)
            criterio(res, "B2", col, div[peor_n],
                     f"esqueletos distintos ÷ ítems; peor nivel {peor_n}: {div[peor_n]:.2f} ({len(esqs)} esqueletos en {len(por_nivel[peor_n])} ítems; el más repetido sale {rep} veces: «{esq[:120]}»)",
                     ejemplo_de(ej))
    # B3 misma respuesta
    peor_b3 = (0, None, None, None)
    for n, lista in por_nivel.items():
        frac, limite, resp = C.reparto_respuestas(lista, ub["misma_respuesta"])
        exceso = frac - limite
        if peor_b3[1] is None or exceso > peor_b3[0]:
            peor_b3 = (exceso, n, frac, (limite, resp))
    if peor_b3[1] is not None:
        exceso, n, frac, (limite, resp) = peor_b3
        col = C.ROJO if frac > max(ub["misma_respuesta"]["rojo_mayor_que"], limite) else (C.AMBAR if frac > limite else C.VERDE)
        ej = next((i for i in por_nivel[n] if i["correcta"] == resp), None)
        criterio(res, "B3", col, round(frac, 3), f"nivel {n}: «{resp[:60]}» es la correcta en el {frac:.0%} de los ítems (límite {limite:.0%})", ejemplo_de(ej))
    # B4 posición
    frac, limite, pos = C.reparto_posiciones(items, ub["posicion_correcta"])
    if frac is not None:
        col = C.ROJO if frac > max(ub["posicion_correcta"]["rojo_mayor_que"], limite) else (C.AMBAR if frac > limite else C.VERDE)
        criterio(res, "B4", col, round(frac, 3), f"la correcta va en la posición {pos + 1} en el {frac:.0%} de las elecciones (límite {limite:.0%})")
    # B5 ronda simulada
    if not estatico:
        tot = malas = 0
        ej = None
        for n, lista in por_nivel.items():
            r, m, e = C.rondas_con_repeticion(lista, ub["ronda_simulada"]["tamano"])
            tot, malas = tot + r, malas + m
            ej = ej or e
        if tot:
            frac = malas / tot
            col = C.ROJO if frac > ub["ronda_simulada"]["rojo_si_fraccion_rondas"] else (C.AMBAR if frac > ub["ronda_simulada"]["ambar_si_fraccion_rondas"] else C.VERDE)
            criterio(res, "B5", col, round(frac, 3), f"{malas} de {tot} rondas de 10 repiten una entrada de banco" + (f" (p. ej. {ej[0][:60]} en {', '.join(ej[1])})" if ej else ""))

    # C. Utilidad -----------------------------------------------------------------------------
    sp = C.pistas_superficiales(items)
    if sp:
        uc = u["C_utilidad"]["pista_superficial"]
        malas = []
        if sp["larga"] > uc["mas_larga_mayor_que"]:
            malas.append(("la correcta es la opción más larga", sp["larga"], sp["ejemplos"].get("larga")))
        if sp["formato"] > uc["otras_mayor_que"]:
            malas.append(("la correcta es la única con otro formato", sp["formato"], sp["ejemplos"].get("formato")))
        if sp["palabras"] > uc["otras_mayor_que"]:
            malas.append(("solo la correcta comparte palabras con el enunciado", sp["palabras"], sp["ejemplos"].get("palabras")))
        res["metricas"]["pistas_superficiales"] = {k: round(sp[k], 3) for k in ("larga", "formato", "palabras")}
        if malas:
            criterio(res, "C2", C.AMBAR, round(max(m[1] for m in malas), 3), "; ".join(f"{t}: {v:.0%}" for t, v, _ in malas), ejemplo_de(malas[0][2]))
        else:
            criterio(res, "C2", C.VERDE, round(max(sp["larga"], sp["formato"], sp["palabras"]), 3),
                     f"más larga {sp['larga']:.0%}, formato {sp['formato']:.0%}, palabras {sp['palabras']:.0%}")
    if 4 in por_nivel:
        rn = [C.rasgos_numericos(i["enunciado"] + " " + " ".join(i["opciones"])) for i in por_nivel[4]]
        res["nivel4"] = {"mecanica": items[0]["mecanica"], "max_cifras": max(r["max_cifras"] for r in rn),
                         "decimales": sum(r["decimales"] for r in rn) / len(rn), "fracciones": sum(r["fracciones"] for r in rn) / len(rn),
                         "ejemplo": ejemplo_de(por_nivel[4][0])}

    # D. Progresión ---------------------------------------------------------------------------
    if not estatico and len(por_nivel) >= 2:
        ud = u["D_progresion"]
        simple = {n: round(sum(C.medida_dificultad(i) for i in l) / len(l), 3) for n, l in por_nivel.items()}
        gen = {n: round(sum((i["complejidad"] or 0) for i in l) / len(l), 3) for n, l in por_nivel.items()}
        res["metricas"]["dificultad_simple"] = simple
        res["metricas"]["complejidad_generador"] = gen
        ok_s, sube_s, baja_s = C.progresion(simple, ud["tolerancia_relativa"], ud["subida_minima_1_a_6"])
        ok_g, sube_g, baja_g = C.progresion(gen, ud["tolerancia_relativa"], ud["subida_minima_1_a_6"])
        if res["banco_fijo"]:
            # Regla registrada para los bancos fijos: manda la complejidad del generador (dificultad
            # de la frase o la entrada del banco); la medida simple solo informa.
            bueno, sube, baja, medida = ok_g, sube_g, baja_g, "complejidad del generador (banco fijo)"
        else:
            bueno, sube, baja, medida = ok_s, sube_s, baja_s, "medida simple"
        if bueno and sube:
            col, det = C.VERDE, f"{medida}: " + " → ".join(f"{simple[n] if medida == 'medida simple' else gen[n]:.2f}" for n in sorted(simple))
        else:
            otra_ok = (ok_g and sube_g) if medida == "medida simple" else (ok_s and sube_s)
            col = C.AMBAR if otra_ok else C.ROJO
            partes = []
            if baja:
                partes.append(f"baja del nivel {baja[0]} ({baja[2]:.2f}) al {baja[1]} ({baja[3]:.2f})")
            if not sube:
                partes.append("sin subida real del nivel 1 al 6")
            det = f"{medida}: " + "; ".join(partes) + (" (la otra medida sí sube)" if otra_ok else " (la otra medida tampoco sube)")
        ej = ejemplo_de(por_nivel[baja[1]][0]) if baja else ejemplo_de(por_nivel[max(por_nivel)][0])
        criterio(res, "D", col, simple, det, ej)

    # E. Andamiaje ----------------------------------------------------------------------------
    ue = u["E_andamiaje"]
    p1 = [i for i in items if i["peldano"] == 1]
    if p1 and not estatico:
        con = [i for i in p1 if i["pasos"]]
        con_porque = [i for i in con if all(p.get("porque") for p in i["pasos"])
                      or any(p.get("porque") for p in i["pasos"])]
        if not con:
            criterio(res, "E2", C.AMBAR, 0, "peldaño 1 sin ejemplo resuelto (sin pasos)", ejemplo_de(p1[0]))
        elif len(con_porque) < len(con):
            criterio(res, "E2", C.AMBAR, round(len(con_porque) / len(p1), 3), "hay pasos, pero algunos ejemplos no explican ningún porqué", ejemplo_de(con[0]))
        else:
            criterio(res, "E2", C.VERDE, round(len(con) / len(p1), 3), f"ejemplo resuelto con porqués en el {len(con) / len(p1):.0%} de los ítems")
    con_pistas = [i for i in items if i["pistas"]]
    if con_pistas:
        regalan = [i for i in con_pistas if C.pista_regala(i, ue["pista_regala"]["longitud_minima_respuesta"])]
        grad = [C.pistas_graduadas(i) for i in con_pistas]
        no_grad = [i for i, g in zip(con_pistas, grad) if g is False]
        una = sum(1 for g in grad if g is None)
        frac = len(regalan) / len(con_pistas)
        col = C.ROJO if frac > ue["pista_regala"]["rojo_si_fraccion"] else (C.AMBAR if regalan or no_grad else C.VERDE)
        det = [f"la última pista contiene la respuesta en {len(regalan)} de {len(con_pistas)} ítems ({frac:.0%})"] if regalan else []
        if no_grad:
            det.append(f"pistas que no van de general a concreta en {len(no_grad)} ítems")
        if una == len(con_pistas):
            det.append("una sola pista (no hay gradación posible)")
        ej = regalan[0] if regalan else (no_grad[0] if no_grad else None)
        e = ejemplo_de(ej)
        if e and ej:
            e["pistas"] = ej["pistas"]
        criterio(res, "E3", col, round(frac, 3), "; ".join(det) or "graduadas y sin la respuesta literal", e)
    res["ayudas_por_peldano"] = {i["peldano"]: 0 for i in items}
    for p in res["ayudas_por_peldano"]:
        sel = [i for i in items if i["peldano"] == p]
        res["ayudas_por_peldano"][p] = round(sum(len(i["pistas"]) + (1 if i["ejemplo"] and i["peldano"] <= 2 else 0) for i in sel) / len(sel), 2)
    # E5: cada mensaje de error con su error típico.
    hab = [e for i in items for e in i["errores_habituales"]]
    if hab:
        sin = [e for e in hab if not e.get("error")]
        col = C.VERDE if not sin else (C.ROJO if len(sin) / len(hab) > 0.10 else C.AMBAR)
        ej = next((i for i in items for e in i["errores_habituales"] if not e.get("error")), None)
        e = ejemplo_de(ej)
        if e and ej:
            e["feedback_sin_error"] = next(x["feedback"] for x in ej["errores_habituales"] if not x.get("error"))[:160]
        criterio(res, "E5", col, round(1 - len(sin) / len(hab), 3), f"{len(hab) - len(sin)} de {len(hab)} mensajes de error llevan su error típico", e)
    else:
        criterio(res, "E5", C.AMBAR if items[0]["mecanica"] in ("eleccion", "numerico") else C.VERDE, None,
                 "ningún mensaje por error típico" + (" (elección o numérico: debería tenerlos)" if items[0]["mecanica"] in ("eleccion", "numerico") else " (mecánica sin distractores discretos)"),
                 ejemplo_de(items[0]))
    # E6: contrato de intento (pista para el reintento en peldaños 1-2; variante sin ayudas posible).
    baja = [i for i in items if i["peldano"] <= 2]
    if baja:
        sin_pista = [i for i in baja if not i["pistas"] and not any(e.get("feedback") for e in i["errores_habituales"])]
        col = C.AMBAR if sin_pista else C.VERDE
        criterio(res, "E6", col, round(1 - len(sin_pista) / len(baja), 3),
                 f"{len(sin_pista)} ítems de peldaño 1–2 sin pista ni mensaje para el reintento" if sin_pista else "pista o mensaje para el reintento; la variante sin ayudas sale de la misma plantilla (peldaño ≥ 3)",
                 ejemplo_de(sin_pista[0]) if sin_pista else None)

    # F. Gamificación -------------------------------------------------------------------------
    uf = u["F_gamificacion"]
    seg = [C.segundos(i, uf) for i in items]
    p90 = C.percentil(seg, uf["percentil"])
    largos = [i for i, s in zip(items, seg) if s > uf["max_segundos"]]
    res["metricas"]["segundos_p90"] = round(p90, 1)
    col = C.AMBAR if p90 > uf["max_segundos"] else C.VERDE
    criterio(res, "F1", col, round(p90, 1), f"p90 {p90:.0f} s; {len(largos)} de {len(items)} ítems pasan de {uf['max_segundos']} s"
             + (" (sin contar el texto base, que se lee una vez)" if any(i["textoRef"] for i in items) else ""),
             ejemplo_de(max(zip(seg, range(len(items))), key=lambda x: x[0]) and items[max(range(len(items)), key=lambda k: seg[k])]) if largos else None)
    faltan = [(i, f) for i in items for f in C.sin_mensaje(i)]
    criterio(res, "F3", C.AMBAR if faltan else C.VERDE, len(faltan),
             f"{len(faltan)} opciones o explicaciones sin mensaje" if faltan else "todas las opciones tienen mensaje",
             dict(ejemplo_de(faltan[0][0]), problema=faltan[0][1]) if faltan else None)

    # Muestra humana: un ítem por nivel (la primera semilla).
    res["muestra"] = []
    for n in sorted(por_nivel):
        i = por_nivel[n][0]
        res["muestra"].append({"nivel": n, "id": i["id"], "peldano": i["peldano"], "patron": i["patron"], "enunciado": i["enunciado"],
                               "opciones": i["opciones"], "correcta": i["correcta"],
                               "distractores": [{"texto": d["texto"], "error": d["error"], "feedback": d["feedback"]} for d in i["distractores"]],
                               "pistas": i["pistas"], "explicacion": i["explicacion"],
                               "pasos": [f"{p.get('frase', '')} → {p.get('resultado', '')}" + (f" ({p['porque']})" if p.get("porque") else "") for p in i["pasos"]]})
    # Esqueletos y patrón por id, para la variedad de las sesiones.
    res["_esq"] = {i["id"]: C.esqueleto(i, ctx["vocabulario"], ctx["nombres"]) for i in items if i["semilla"] is not None and i["semilla"] < 200}
    return res


# ---------------------------------------------------------------------------------------------
# Revisión global
# ---------------------------------------------------------------------------------------------

def bloqueante(ctx, cid):
    u = ctx["umbrales"]
    if cid == "B2":
        return u["B_repeticiones"]["diversidad_esqueletos"].get("bloqueante", True)
    return True


def semaforo(res, ctx):
    col = C.VERDE
    for c in res["criterios"]:
        if c["color"] == C.ROJO and not bloqueante(ctx, c["id"]):
            continue
        col = C.peor(col, c["color"])
    return col


def revisar(ruta_items, ruta_sesiones, ctx):
    resultados = []
    estaticos = defaultdict(list)
    grupo, actual = [], None
    for o in lineas(ruta_items):
        it = C.normalizar(o)
        if it["estatico"]:
            estaticos[it["plantilla"]].append(it)
            continue
        if it["plantilla"] != actual and grupo:
            resultados.append(analizar(actual, grupo, ctx))
            grupo = []
        actual = it["plantilla"]
        grupo.append(it)
    if grupo:
        resultados.append(analizar(actual, grupo, ctx))
    for pid, lista in sorted(estaticos.items()):
        resultados.append(analizar(pid, lista, ctx))
    print(f"analizadas {len(resultados)} plantillas y grupos de estáticos", file=sys.stderr)

    glob_ = {}
    # B1 entre plantillas: mismo ítem visible en dos plantillas.
    donde = defaultdict(set)
    ejemplo_id = {}
    for r in resultados:
        for h, iid in r["huellas"].items():
            donde[h].add(r["plantilla"])
            ejemplo_id.setdefault((h, r["plantilla"]), iid)
    cruces = Counter()
    ej_cruce = {}
    for h, ps in donde.items():
        if len(ps) > 1:
            par = tuple(sorted(ps))
            cruces[par] += 1
            ej_cruce.setdefault(par, [ejemplo_id[(h, p)] for p in par])
    glob_["duplicados_entre_plantillas"] = [{"plantillas": list(p), "items": n, "ejemplo": ej_cruce[p]} for p, n in cruces.most_common()]
    por_plantilla_cruce = Counter()
    for p, n in cruces.items():
        for x in p:
            por_plantilla_cruce[x] += n
    for r in resultados:
        n_dentro = r["metricas"]["duplicados_exactos_por_nivel"]
        n_fuera = por_plantilla_cruce.get(r["plantilla"], 0)
        otros = [d for d in glob_["duplicados_entre_plantillas"] if r["plantilla"] in d["plantillas"]]
        col = C.AMBAR if n_fuera else C.VERDE
        det = "duplicados exactos dentro de la plantilla (por nivel): " + ", ".join(f"n{k} {v:.0%}" for k, v in sorted(n_dentro.items()))
        if n_fuera:
            det += f"; {n_fuera} ítems idénticos en otra plantilla ({', '.join(x for d in otros for x in d['plantillas'] if x != r['plantilla'])})"
        r["criterios"].insert(3, {"id": "B1", "nombre": NOMBRES_CRITERIO["B1"], "color": col, "valor": n_fuera, "detalle": det,
                                  "ejemplo": {"ids": otros[0]["ejemplo"]} if otros else None})
        del r["huellas"]

    # A4: errores que no usa ninguna plantilla.
    usados_plantilla = set().union(*[set(r["errores_usados"]) for r in resultados if not r["estatico"]])
    usados_estatico = set().union(*[set(r["errores_usados"]) for r in resultados if r["estatico"]])
    remedios = {e["remedio"].get("plantilla") for e in ctx["errores"].values()}
    glob_["errores_sin_plantilla"] = sorted(set(ctx["errores"]) - usados_plantilla)
    glob_["errores_solo_estaticos"] = sorted((set(ctx["errores"]) - usados_plantilla) & usados_estatico)
    glob_["errores_sin_uso"] = sorted(set(ctx["errores"]) - usados_plantilla - usados_estatico)
    glob_["remedios_inexistentes"] = sorted(p for p in remedios if p and p not in ctx["plantillas"])

    # C1: competencias de las plantillas que no salen en equivalencias.json.
    glob_["competencias_sin_equivalencia"] = sorted({(r["competencia"], r["plantilla"]) for r in resultados
                                                     if not r["estatico"] and r["competencia"] not in ctx["en_equivalencias"]})

    # C3: nivel 4 frente a las preguntas oficiales de su competencia.
    fc = ctx["umbrales"]["C_utilidad"]["nivel4_examen"]["factor_magnitud"]
    c3 = []
    por_comp = defaultdict(list)
    for r in resultados:
        if r.get("nivel4") and not r["estatico"]:
            por_comp[r["competencia"]].append(r)
    for comp, rs in sorted(por_comp.items()):
        ofi = ctx["oficiales"].get(comp, [])
        if not ofi:
            continue
        ro = [C.rasgos_numericos(q["enunciado"]) for q in ofi]
        o_cifras = max(x["max_cifras"] for x in ro)
        o_dec = any(x["decimales"] for x in ro)
        o_frac = any(x["fracciones"] for x in ro)
        a_cifras = max(r["nivel4"]["max_cifras"] for r in rs)
        a_dec = max(r["nivel4"]["decimales"] for r in rs)
        a_frac = max(r["nivel4"]["fracciones"] for r in rs)
        mecs = sorted({r["nivel4"]["mecanica"] for r in rs})
        dif = []
        if o_cifras and a_cifras and 10 ** o_cifras >= fc * 10 ** a_cifras:
            dif.append(f"el examen usa números de hasta {o_cifras} cifras; el nivel 4 de la app, de hasta {a_cifras}")
        if o_dec and a_dec == 0:
            dif.append("el examen lleva decimales y el nivel 4 nunca")
        if o_frac and a_frac == 0 and comp.startswith("MAT"):
            dif.append("el examen lleva fracciones y el nivel 4 nunca")
        if all(m in ("eleccion", "verdaderoFalso", "emparejar") for m in mecs):
            dif.append(f"el examen pide producir la respuesta por escrito; el nivel 4 solo pide reconocer ({', '.join(mecs)})")
        c3.append({"competencia": comp, "oficiales": [f"{q['examen']} n.º {q['numero']}" for q in ofi], "mecanicas_nivel4": mecs,
                   "diferencias": dif, "ejemplo_oficial": ofi[0]["enunciado"][:200], "ejemplo_app": rs[0]["nivel4"]["ejemplo"]})
    glob_["nivel4_frente_examen"] = c3

    # E1, E2, E4 por competencia del Camino.
    pel = defaultdict(set)
    ayudas = defaultdict(lambda: defaultdict(list))
    for r in resultados:
        if r["estado"] != "aprobado":
            continue
        pel[r["competencia"]].add(r["peldano"])
        for p, a in r["ayudas_por_peldano"].items():
            ayudas[r["competencia"]][int(p)].append(a)
    for r in resultados:
        if r["estatico"]:
            pass
    camino = []
    for c in ctx["competencias"]:
        if c["equivaleA"] and c["id"] not in pel:
            continue
        tiene = sorted(pel.get(c["id"], []))
        if not tiene:
            camino.append({"competencia": c["id"], "nombre": c["nombre"], "peldanos": [], "faltan": [1, 2, 3, 4, 5], "ayudas": {}, "retirada": None, "sin_contenido": True})
            continue
        med = {p: round(sum(v) / len(v), 2) for p, v in sorted(ayudas[c["id"]].items())}
        ps = sorted(med)
        retirada = all(med[b] <= med[a] for a, b in zip(ps, ps[1:]))
        camino.append({"competencia": c["id"], "nombre": c["nombre"], "peldanos": tiene, "faltan": [p for p in range(1, 6) if p not in tiene],
                       "ayudas": med, "retirada": retirada, "sin_contenido": False})
    glob_["camino"] = camino

    # F2: variedad en las sesiones diarias simuladas.
    esq = {}
    for r in resultados:
        esq.update(r.pop("_esq"))
    uf = ctx["umbrales"]["F_gamificacion"]
    ses = []
    if ruta_sesiones and os.path.exists(ruta_sesiones):
        for s in lineas(ruta_sesiones):
            ids = [i["id"] for i in s["items"]]
            claves = []
            for i in s["items"]:
                base = re.sub(r"@d\d+(p\d+)?#", "#", i["id"])
                claves.append(esq.get(i["id"]) or esq.get(base) or (i["plantilla"] or i["id"]) + "|" + re.sub(r"\d+", "N", i["enunciado"]))
            patrones = [i["juego"] or i["mecanica"] for i in s["items"]]
            re_, ve = C.rachas(claves)
            rp, vp = C.rachas(patrones)
            ses.append({"foco": s["foco"], "n": s["n"], "semilla": s["semilla"], "enCurso": s["enCurso"], "items": len(ids),
                        "racha_esqueleto": re_, "esqueleto": (ve or "")[:120], "racha_patron": rp, "patron": vp,
                        "ok": re_ <= uf["max_seguidos_esqueleto"] and rp <= uf["max_seguidos_patron"],
                        "secuencia": [f"{i['competencia']}·{i['juego'] or i['mecanica']}" for i in s["items"]]})
    glob_["sesiones"] = ses

    for r in resultados:
        r["semaforo"] = semaforo(r, ctx)
    return resultados, glob_


# ---------------------------------------------------------------------------------------------
# Importancia de los problemas
# ---------------------------------------------------------------------------------------------

PESO_CRITERIO = {"A1": 10, "A2": 6, "A3": 4, "E3": 5, "D": 4, "B3": 3, "B4": 3, "C2": 3, "B2": 2, "B5": 2, "E2": 2,
                 "E5": 2, "B1": 1, "E6": 1, "F1": 1, "F3": 2}


def problemas(resultados, ctx):
    lista = []
    for r in resultados:
        if r["estado"] != "aprobado" and not r["estatico"]:
            continue
        peso_comp = 1 + ctx["plano"].get(r["competencia"], 0)
        for c in r["criterios"]:
            if c["color"] == C.VERDE:
                continue
            sev = 3 if c["color"] == C.ROJO else 1
            lista.append({"plantilla": r["plantilla"], "competencia": r["competencia"], "criterio": c["id"], "nombre": c["nombre"],
                          "color": c["color"], "detalle": c["detalle"], "ejemplo": c["ejemplo"],
                          "puntos": sev * PESO_CRITERIO.get(c["id"], 1) * peso_comp})
    lista.sort(key=lambda x: -x["puntos"])
    return lista


RECOMENDACION = {
    "A1": "Corregir el generador para que descarte el caso (opciones iguales o equivalentes) antes de aprobar.",
    "A2": "Revisar la redacción de la plantilla; es un fallo visible para el usuario.",
    "A3": "Añadir el error típico que delata cada distractor o un patrón de detección en errores.json.",
    "B1": "Evitar que dos plantillas produzcan el mismo ítem (o retirar una).",
    "B2": "Añadir redacciones y contextos a la plantilla, o variar la estructura del caso entre semillas.",
    "B3": "Equilibrar las respuestas posibles del generador en ese nivel.",
    "B4": "Barajar las opciones con la semilla también en este generador.",
    "B5": "Impedir que una ronda repita la misma entrada del banco (huella por entrada, como en fraseHueco).",
    "C2": "Igualar la longitud y el formato de los distractores con la correcta.",
    "D": "Revisar la tabla de niveles del generador para que la dificultad no baje.",
    "E2": "Dar pasos con su porqué al ejemplo resuelto del peldaño 1.",
    "E3": "Reescribir la última pista para que guíe sin dar la respuesta.",
    "E5": "Etiquetar cada mensaje de error con su error típico.",
    "E6": "Añadir una pista para el reintento.",
    "F1": "Acortar el enunciado o partir el ítem en pasos.",
    "F3": "Escribir un mensaje para cada opción.",
}


# ---------------------------------------------------------------------------------------------
# Salidas
# ---------------------------------------------------------------------------------------------

ICONO = {C.VERDE: "🟢", C.AMBAR: "🟡", C.ROJO: "🔴"}


def md_ejemplo(e):
    if not e:
        return ""
    if "ids" in e:
        return "ids: " + ", ".join(f"`{x}`" for x in e["ids"])
    t = f"`{e.get('id', '')}` «{e.get('enunciado', '')}»"
    if e.get("correcta"):
        t += f" → **{e['correcta']}**"
    if e.get("opciones"):
        t += " [" + " · ".join(e["opciones"]) + "]"
    if e.get("problema"):
        t += f" — {e['problema']}"
    if e.get("pistas"):
        t += " — pistas: " + " / ".join(f"«{p}»" for p in e["pistas"])
    if e.get("feedback_sin_error"):
        t += f" — mensaje sin error: «{e['feedback_sin_error']}»"
    return t.replace("|", "\\|").replace("\n", " ")


def escribir(resultados, glob_, ctx, info):
    plantillas = [r for r in resultados if not r["estatico"]]
    aprob = [r for r in plantillas if r["estado"] == "aprobado"]
    cuenta = Counter(r["semaforo"] for r in aprob)
    cuenta_todas = Counter(r["semaforo"] for r in plantillas)
    rojas_aprob = [r for r in aprob if r["semaforo"] == C.ROJO]
    probs = problemas(resultados, ctx)
    # Los 10 más importantes: como mucho 3 por criterio, para que no los acapare uno solo.
    top, por_crit = [], Counter()
    for p in probs:
        if por_crit[p["criterio"]] < 3:
            top.append(p)
            por_crit[p["criterio"]] += 1
        if len(top) == 10:
            break
    rojos_por_criterio = Counter(c["id"] for r in aprob for c in r["criterios"] if c["color"] == C.ROJO)
    solo_b2 = [r["plantilla"] for r in rojas_aprob if {c["id"] for c in r["criterios"] if c["color"] == C.ROJO} == {"B2"}]
    ambar_por_criterio = Counter(c["id"] for r in aprob for c in r["criterios"] if c["color"] == C.AMBAR)

    salida = {"version": 1, "fecha": info["fecha"], "volcado": info, "umbrales": ctx["umbrales"],
              "resumen": {"plantillas": len(plantillas), "aprobadas": len(aprob),
                          "aprobadas_por_color": dict(cuenta), "todas_por_color": dict(cuenta_todas),
                          "aprobadas_en_rojo": [r["plantilla"] for r in rojas_aprob],
                          "rojos_por_criterio": dict(rojos_por_criterio), "ambar_por_criterio": dict(ambar_por_criterio),
                          "rojas_solo_por_B2": solo_b2},
              "top10": top, "plantillas": resultados, "global": glob_}
    (REVISION / "revisor.json").write_text(json.dumps(salida, ensure_ascii=False, indent=1, default=str) + "\n", encoding="utf-8")

    L = []
    L.append("# Informe del revisor de preguntas\n")
    L.append(f"Generado por `tools/revisor/revisar.py` el {info['fecha']}. Volcado: {info['items']} ítems generados "
             f"({info['semillas']} semillas × 6 niveles de {len(plantillas)} plantillas) y {info['estaticos']} ítems estáticos; "
             f"{info['sesiones']} sesiones diarias simuladas. Origen del volcado: {info['origen']}. Umbrales: `tools/revisor/umbrales.json`.\n")
    L.append("## Resumen\n")
    L.append(f"De las **{len(aprob)} plantillas aprobadas**: **{cuenta.get(C.VERDE, 0)} en verde**, **{cuenta.get(C.AMBAR, 0)} en ámbar** y "
             f"**{cuenta.get(C.ROJO, 0)} en rojo**. Las {len(plantillas) - len(aprob)} en borrador: "
             + ", ".join(f"{n} en {c}" for c, n in Counter(r['semaforo'] for r in plantillas if r['estado'] != 'aprobado').items()) + ".\n")
    if rojas_aprob:
        L.append(f"**El comprobador (`tools/revisor/comprobar.py`) falla hoy:** hay {len(rojas_aprob)} plantillas aprobadas en rojo. "
                 "Según la regla del encargo, no pueden seguir aprobadas hasta que la dirección decida (corregir, pasar a borrador o ajustar un umbral).\n")
    if rojas_aprob:
        L.append(f"De esas {len(rojas_aprob)}, **{len(solo_b2)} están en rojo solo por la diversidad de esqueletos (B2)**: son ejercicios de práctica con una sola redacción "
                 "en los que cambian los números o la palabra del banco, que el umbral del encargo (rojo por debajo de 0,10 esqueletos por ítem) cuenta como casi duplicados. "
                 f"Las otras {len(rojas_aprob) - len(solo_b2)} tienen además algún problema de validez, repetición, pistas o dificultad.\n")
    L.append("Criterios que ponen en rojo alguna plantilla aprobada: " + (", ".join(f"{NOMBRES_CRITERIO.get(k, k)} ({k}) en {n}" for k, n in rojos_por_criterio.most_common()) or "ninguno") + ".  ")
    L.append("En ámbar: " + (", ".join(f"{k} en {n}" for k, n in ambar_por_criterio.most_common()) or "ninguno") + ".\n")
    L.append("### Los 10 problemas más importantes\n")
    L.append("Ordenados por gravedad (rojo pesa 3, ámbar 1) × peso del criterio × (1 + preguntas oficiales de la competencia en el plano). Como mucho tres por criterio.\n")
    for k, p in enumerate(top, 1):
        L.append(f"{k}. {ICONO[p['color']]} **{p['plantilla']}** ({p['competencia']}) · {p['criterio']} {p['nombre']}: {p['detalle']}  ")
        if p["ejemplo"]:
            L.append(f"   Ejemplo: {md_ejemplo(p['ejemplo'])}  ")
        L.append(f"   Recomendación: {RECOMENDACION.get(p['criterio'], '')}")
    L.append("")

    L.append("## Problemas globales\n")
    L.append(f"- **Errores típicos que no usa ninguna plantilla (A4):** {len(glob_['errores_sin_plantilla'])} de {len(ctx['errores'])}. "
             f"De ellos, {len(glob_['errores_solo_estaticos'])} los usan solo ítems estáticos y {len(glob_['errores_sin_uso'])} no los usa nada: "
             + (", ".join(f"`{e}`" for e in glob_["errores_sin_uso"]) or "ninguno") + ".")
    if glob_["errores_solo_estaticos"]:
        L.append("  - Solo en estáticos: " + ", ".join(f"`{e}`" for e in glob_["errores_solo_estaticos"]) + ".")
    if glob_["remedios_inexistentes"]:
        L.append("- **Remedios que apuntan a plantillas que no existen:** " + ", ".join(glob_["remedios_inexistentes"]))
    L.append(f"- **Plantillas cuya competencia no aparece en `equivalencias.json` (C1):** {len(glob_['competencias_sin_equivalencia'])}"
             + (": " + ", ".join(f"{c} ({p})" for c, p in glob_["competencias_sin_equivalencia"]) if glob_["competencias_sin_equivalencia"] else "") + ".")
    dup = glob_["duplicados_entre_plantillas"]
    L.append(f"- **Ítems idénticos en dos plantillas (B1):** {sum(d['items'] for d in dup)} en {len(dup)} pares"
             + (": " + "; ".join(f"{' = '.join(d['plantillas'])} ({d['items']})" for d in dup[:12]) if dup else "") + ".")
    ses = glob_["sesiones"]
    malas = [s for s in ses if not s["ok"]]
    L.append(f"- **Variedad en la sesión diaria (F2):** {len(ses)} sesiones simuladas con el constructor real (`ConstructorSesion`, usuario nuevo sin repasos ni remedios; "
             f"el plan se rota para cambiar la competencia en curso). {len(malas)} incumplen «máx. {ctx['umbrales']['F_gamificacion']['max_seguidos_esqueleto']} seguidos del mismo esqueleto "
             f"y máx. {ctx['umbrales']['F_gamificacion']['max_seguidos_patron']} del mismo patrón».")
    for s in malas[:6]:
        L.append(f"  - {s['foco']}, {s['n']} ítems, semilla {s['semilla']} (en curso {s['enCurso']}): {s['racha_esqueleto']} seguidos del mismo esqueleto, "
                 f"{s['racha_patron']} seguidos del patrón «{s['patron']}». Secuencia: {' → '.join(s['secuencia'][:12])}")
    L.append("")
    L.append("### Andamiaje por competencia del Camino (E1 y E4)\n")
    L.append("Peldaños con plantillas aprobadas y ayudas medias por peldaño (pistas + ejemplo resuelto en los peldaños 1–2). "
             "Los ítems estáticos no cuentan aquí. «Retirada» = las ayudas no suben de un peldaño al siguiente.\n")
    L.append("| Competencia | Peldaños | Faltan | Ayudas por peldaño | Retirada |")
    L.append("|---|---|---|---|---|")
    for c in glob_["camino"]:
        if c["sin_contenido"]:
            L.append(f"| {c['competencia']} {c['nombre']} | — | sin plantillas aprobadas | — | — |")
        else:
            L.append(f"| {c['competencia']} {c['nombre']} | {', '.join(map(str, c['peldanos']))} | {', '.join(map(str, c['faltan'])) or '—'} | "
                     f"{' · '.join(f'p{p}: {a}' for p, a in c['ayudas'].items())} | {'sí' if c['retirada'] else '**no**'} |")
    completas = sum(1 for c in glob_["camino"] if not c["sin_contenido"] and not c["faltan"])
    con = sum(1 for c in glob_["camino"] if not c["sin_contenido"])
    L.append(f"\n{completas} de {con} competencias con plantillas tienen los 5 peldaños (Descubrir, Practicar, Resolver, Transferir y Dominar) solo con plantillas.\n")
    L.append("Contrato de intento (E6) en el código: `FlujoIntento` (primer intento → pista y reintento → solución) y `RetencionJuegos` (variante sin ayudas a los 2 días) en `Educulter/Core/Juegos/ContratoIntento.swift`. "
             "Por ítem se comprueba que los peldaños 1–2 tienen pista o mensaje para el reintento (columna E6 de la tabla).\n")
    L.append("### Nivel 4 frente al examen (C3)\n")
    L.append("| Competencia | Preguntas oficiales | Mecánicas del nivel 4 | Diferencias claras |")
    L.append("|---|---|---|---|")
    for c in glob_["nivel4_frente_examen"]:
        L.append(f"| {c['competencia']} | {len(c['oficiales'])} | {', '.join(c['mecanicas_nivel4'])} | {'; '.join(c['diferencias']) or '—'} |")
    L.append("")

    L.append("## Tabla por plantilla\n")
    L.append("Columnas: semáforo global y color de cada criterio (A1 una correcta, A2 enunciado, A3 distractores con error, B1 duplicados, B2 diversidad o cobertura, "
             "B3 misma respuesta, B4 posición, B5 banco en la ronda, C2 pistas superficiales, D dificultad, E2 ejemplo, E3 pistas, E5 mensajes con error, E6 reintento, "
             "F1 tiempo, F3 mensajes). «·» = no aplica.\n")
    cols = ["A1", "A2", "A3", "B1", "B2", "B3", "B4", "B5", "C2", "D", "E2", "E3", "E5", "E6", "F1", "F3"]
    L.append("| Plantilla | Estado | Tipo · mecánica | Sem. | " + " | ".join(cols) + " |")
    L.append("|" + "---|" * (4 + len(cols)))
    for r in sorted(resultados, key=lambda r: (r["estatico"], -C.ORDEN[r["semaforo"]], r["plantilla"])):
        cc = {c["id"]: c["color"] for c in r["criterios"]}
        L.append(f"| {r['plantilla']} | {r['estado'][:4]} | {r['tipo']} · {r['mecanica']} | {ICONO[r['semaforo']]} | "
                 + " | ".join(ICONO.get(cc.get(k), "·") for k in cols) + " |")
    L.append("")
    L.append("## Detalle de cada plantilla con problemas\n")
    L.append("Un ejemplo real del volcado para cada criterio en ámbar o rojo.\n")
    for r in sorted(resultados, key=lambda r: (r["estatico"], -C.ORDEN[r["semaforo"]], r["plantilla"])):
        malos = [c for c in r["criterios"] if c["color"] != C.VERDE]
        if not malos:
            continue
        L.append(f"### {ICONO[r['semaforo']]} {r['plantilla']} · {r['competencia']} · {r['tipo']} ({r['estado']})\n")
        for c in malos:
            L.append(f"- {ICONO[c['color']]} **{c['id']} {c['nombre']}:** {c['detalle']}" + (f"  \n  Ejemplo: {md_ejemplo(c['ejemplo'])}" if c["ejemplo"] else ""))
        L.append("")
    (REVISION / "REVISOR_INFORME.md").write_text("\n".join(L) + "\n", encoding="utf-8")

    M = ["# Muestra para revisión humana\n",
         f"Seis ítems por plantilla (uno por nivel, semilla 0 del volcado del {info['fecha']}), con respuesta, distractores, error típico, pistas y explicación. "
         "Generado por `tools/revisor/revisar.py`; no se edita a mano.\n"]
    for r in sorted(plantillas, key=lambda r: r["plantilla"]):
        M.append(f"## {r['plantilla']} · {r['competencia']} · {r['tipo']} · {r['mecanica']} · {r['estado']} · {ICONO[r['semaforo']]}\n")
        for m in r["muestra"]:
            M.append(f"**Nivel {m['nivel']}** (peldaño {m['peldano']}, `{m['id']}`, patrón {m['patron']})  ")
            M.append(f"Enunciado: {m['enunciado']}  ")
            if m["opciones"] and r["mecanica"] in ("eleccion", "verdaderoFalso"):
                M.append("Opciones: " + " · ".join(m["opciones"]) + "  ")
            elif m["opciones"]:
                M.append("Piezas: " + " · ".join(m["opciones"][:14]) + ("…" if len(m["opciones"]) > 14 else "") + "  ")
            M.append(f"Respuesta: **{m['correcta']}**  ")
            for d in m["distractores"]:
                M.append(f"- Distractor «{d['texto']}» → `{d['error'] or 'sin error típico'}`: {d['feedback']}")
            if m["pistas"]:
                M.append("Pistas: " + " / ".join(f"«{p}»" for p in m["pistas"]) + "  ")
            if m["pasos"]:
                M.append("Ejemplo resuelto: " + " · ".join(m["pasos"]) + "  ")
            M.append(f"Explicación: {m['explicacion']}\n")
    (REVISION / "MUESTRA_HUMANA.md").write_text("\n".join(M) + "\n", encoding="utf-8")
    return salida


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--exportar", action="store_true", help="regenera el volcado con tools/revisor/exportar.sh")
    ap.add_argument("--semillas", type=int, default=200)
    ap.add_argument("--items", default=str(REVISION / "items.jsonl"))
    ap.add_argument("--sesiones", default=str(REVISION / "sesiones.jsonl"))
    a = ap.parse_args()
    if a.exportar or not os.path.exists(a.items):
        subprocess.run([str(RAIZ / "tools/revisor/exportar.sh"), str(a.semillas)], check=True)
    ctx = contexto()
    resultados, glob_ = revisar(a.items, a.sesiones, ctx)
    n_items = sum(r["n_items"] for r in resultados if not r["estatico"])
    n_est = sum(r["n_items"] for r in resultados if r["estatico"])
    import datetime
    info = {"fecha": datetime.date.today().isoformat(), "items": n_items, "estaticos": n_est, "semillas": a.semillas,
            "sesiones": len(glob_["sesiones"]), "origen": "motor Swift compilado en " + ("Linux" if sys.platform.startswith("linux") else sys.platform),
            "sha_items": hashlib.sha256(open(a.items, "rb").read()).hexdigest()[:16]}
    sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
    import comprobar
    info["huella_plantillas"] = comprobar.huella_plantillas()
    s = escribir(resultados, glob_, ctx, info)
    print(json.dumps(s["resumen"], ensure_ascii=False))


if __name__ == "__main__":
    main()
