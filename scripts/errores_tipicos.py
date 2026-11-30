#!/usr/bin/env python3
"""Catálogo de errores típicos (Fase 05E parte 2, §4, D-107) → Educulter/Content/errores.json.

Cada error tiene un id `ERR.<competencia>.<n>`, una descripción en segunda persona (≤ 12 palabras),
un remedio (plantilla de la misma competencia, su dificultad y una regla breve) y los patrones que
lo detectan en el feedback de los distractores: `(generador, expresión regular)`. El generador
«estatico» se aplica a los ítems escritos a mano.

Los patrones salen de las formas reales de los distractores (arnés `errores`, 150 semillas × 6
niveles por plantilla aprobada). El test `ErroresTests` comprueba que ningún distractor de una
plantilla aprobada queda sin etiquetar. Idempotente: reescribe el archivo entero.
"""
import json
import pathlib

RAIZ = pathlib.Path(__file__).resolve().parent.parent
SALIDA = RAIZ / "Educulter/Content/errores.json"
PLANTILLAS = RAIZ / "Educulter/Content/plantillas"

DIFICULTAD = {}
for f in PLANTILLAS.glob("*.json"):
    for p in json.loads(f.read_text()):
        DIFICULTAD[p["id"]] = p["dificultad"]

ERRORES = []


def error(competencia, descripcion, remedio, explicacion, *detecta, tarjeta=None, dificultad=None, otra=False, direccion=False):
    """`direccion=True`: texto literal de la dirección; no se recorta aunque pase de los límites (D-143)."""
    n = sum(1 for e in ERRORES if e["competencia"] == competencia) + 1
    assert direccion or len(descripcion.split()) <= 12, descripcion
    assert direccion or len(explicacion) <= 140, explicacion
    assert otra or remedio.rsplit(".", 1)[0] == competencia, (remedio, competencia)
    r = {"plantilla": remedio, "dificultad": dificultad or DIFICULTAD[remedio], "explicacion": explicacion}
    if tarjeta:
        r["tarjeta"] = tarjeta
    ERRORES.append({"id": f"ERR.{competencia}.{n}", "competencia": competencia, "descripcion": descripcion,
                    "remedio": r, "detecta": [{"generador": g, "patron": p} for g, p in detecta]})


# ---------------------------------------------------------------- LENGUA

# Acentuación (LEN.ORT.AGU): sílaba tónica, clase de palabra y reglas de la tilde.
error("LEN.ORT.AGU", "Te cuesta localizar la sílaba tónica.", "LEN.ORT.AGU.G04",
      "Di la palabra despacio, como si llamaras a alguien: la sílaba que suena más fuerte es la tónica.",
      ("silabaTonica", r"^Pronuncia la palabra despacio"), ("colocarTilde", r"^La sílaba tónica es"),
      ("estatico", r"(?i)pronúncia|suena más fuerte|sílaba tónica|la tónica es"))
error("LEN.ORT.AGU", "Confundes palabras agudas, llanas y esdrújulas.", "LEN.ORT.AGU.G03",
      "Cuenta desde el final: tónica en la última, aguda; en la penúltima, llana; antes, esdrújula.",
      ("clasificarAcentuacion", r"\) es (aguda|llana|esdrújula|sobresdrújula):"),
      ("estatico", r"(?i)(aguda|llana|esdrújula) (sería|es la|tiene)"))
error("LEN.ORT.AGU", "Olvidas la tilde del hiato con vocal cerrada tónica.", "LEN.ORT.AGU.G02",
      "Si la i o la u tónica va junto a a, e, o y forman hiato, llevan tilde siempre: rí-o, ba-úl.",
      ("colocarTilde", r"con hiato: hiato"), dificultad=3)
error("LEN.ORT.AGU", "Olvidas la tilde que exige la regla.", "LEN.ORT.AGU.G01",
      "Agudas con tilde si acaban en vocal, -n o -s; llanas si no; esdrújulas, siempre.",
      ("colocarTilde", r"^«[^»]*» es (aguda|llana|esdrújula|sobresdrújula)"),
      ("estatico", r"(?i)lleva tilde|necesita tilde|falta la tilde"))
error("LEN.ORT.AGU", "Pones tilde donde la regla no la pide.", "LEN.ORT.AGU.G01",
      "Las llanas en vocal, -n o -s y las agudas en otra consonante no llevan tilde.",
      ("colocarTilde", r"^«[^»]*»: "), ("estatico", r"(?i)no lleva tilde|sin tilde"))

# Hiatos (LEN.ORT.HIA): solo ítems estáticos; el remedio es la colocación de tildes del nivel 3 (hiatos).
error("LEN.ORT.HIA", "Confundes hiato y diptongo.", "LEN.ORT.AGU.G02",
      "Vocal cerrada tónica junto a una abierta forma hiato y lleva tilde: rí-o, pa-ís, ba-úl.",
      ("estatico", r"."), dificultad=3, otra=True)

# Diacríticas (LEN.ORT.DIA).
error("LEN.ORT.DIA", "Confundes interrogativos con tilde y relativos sin ella.", "LEN.ORT.DIA.G01",
      "Qué, cómo, cuándo y dónde llevan tilde cuando preguntan o exclaman, también en preguntas indirectas.",
      ("fraseHueco", r"es (interrogativo|relativo o conjunción|comparativo o de modo|adverbio relativo)"),
      ("editor", r"interrogativo"),
      ("estatico", r"(?i)interrogativ|exclamativ|relativo"))
error("LEN.ORT.DIA", "Confundes monosílabos con y sin tilde diacrítica.", "LEN.ORT.DIA.G01",
      "La tilde distingue funciones: tú pronombre / tu posesivo; él / el artículo; sí afirmación / si condición.",
      ("fraseHueco", r"Aquí va «"), ("editor", r"^Piensa en el uso"), ("estatico", r"."))

# Por qué, porque, porqué, por que (LEN.ORT.PQ).
error("LEN.ORT.PQ", "Confundes porque, por qué, porqué y por que.", "LEN.ORT.PQ.G01",
      "Por qué pregunta; porque responde (causa); el porqué es un sustantivo; por que es preposición + que.",
      ("fraseHueco", r"."), ("editor", r"."), ("estatico", r"."))

# Homófonos (LEN.ORT.HOM).
error("LEN.ORT.HOM", "Confundes homófonos con h y sin h.", "LEN.ORT.HOM.G01",
      "Hay es de haber, ahí es lugar, ay es queja; hecho es de hacer, echo de echar; a ver es mirar.",
      ("fraseHueco", r"es (verbo haber|adverbio de lugar|interjección|preposición \+ verbo ver|verbo echar|verbo hacer|verbo hallar|verbo haber o árbol|saludo|onda del mar|preposición de límite|palo de la bandera)"),
      ("editor", r"«(hay|ahí|ay|haber|a ver|echo|hecho|halla|haya|hola|ola|hasta|asta)» es"),
      ("estatico", r"(?i)\bh|hay|ahí|ay\b|haber|hecho|echo"))
error("LEN.ORT.HOM", "Confundes homófonos con b y con v.", "LEN.ORT.HOM.G01",
      "Mira el significado: tubo es pieza hueca y tuvo es de tener; votar es elegir y botar es saltar.",
      ("fraseHueco", r"Aquí va «"), ("editor", r"^Piensa en el uso"), ("estatico", r"."))

# Sintaxis (oracionSimple): las mismas confusiones en las cuatro competencias que lo usan.
SINTAXIS = [
    ("No localizas el sujeto por la concordancia con el verbo.", "SUJ",
     "El sujeto concuerda con el verbo: cambia el número del verbo y mira qué palabras cambian con él.",
     [r"^El sujeto concuerda", r"no concuerda con el verbo"]),
    ("Confundes los pronombres de CD (lo, la) y CI (le).", "PRON",
     "El CD se sustituye por lo, la, los, las; el CI, por le o les (se ante lo, la).",
     [r"se sustituye por"]),
    ("Confundes el complemento directo con otra función.", "CD",
     "El CD responde a «¿qué?» o «¿a quién?» y se sustituye por lo, la, los, las.",
     [r"^El complemento directo responde"]),
    ("Confundes el complemento indirecto con otra función.", "CI",
     "El CI lleva «a» o «para» y se sustituye por le o les.",
     [r"^El complemento indirecto lleva"]),
    ("Confundes los complementos circunstanciales.", "CC",
     "Pregunta al verbo: ¿dónde? (lugar), ¿cuándo? (tiempo), ¿cómo? (modo), ¿con quién? (compañía)…",
     [r"^El complemento circunstancial"]),
    ("No reconoces el atributo de los verbos copulativos.", "ATR",
     "Con ser, estar o parecer, lo que se dice del sujeto es el atributo: predicado nominal.",
     [r"atributo"]),
    ("Confundes oraciones transitivas e intransitivas.", "CLASE",
     "Si el verbo lleva CD, la oración es transitiva; si no lo lleva ni tiene atributo, intransitiva.",
     [r"predicado verbal (con|sin) CD"]),
    # 05H (Rayos X): la capa del verbo.
    ("No localizas el verbo, núcleo del predicado.", "NV",
     "El verbo cambia con el tiempo (ayer, hoy, mañana) y concuerda con el sujeto.",
     [r"^El verbo es la palabra que cambia"]),
]
REMEDIO_SIN = {
    "LEN.SIN.SUJPRED": {"*": "LEN.SIN.SUJPRED.G01"},
    "LEN.SIN.COMPL": {"PRON": "LEN.SIN.COMPL.G06", "*": "LEN.SIN.COMPL.G03"},
    "LEN.SIN.CLASE": {"*": "LEN.SIN.CLASE.G01"},
    "LEN.CLA.SUSTADJ": {"*": "LEN.CLA.SUSTADJ.G01"},
}
USADOS_SIN = {  # qué confusiones aparecen en cada competencia (comprobado con el arnés `etiquetas`)
    "LEN.SIN.SUJPRED": ["SUJ", "NV"],
    "LEN.SIN.COMPL": ["SUJ", "PRON", "CD", "CI", "CC", "ATR", "NV"],
    "LEN.SIN.CLASE": ["ATR", "CLASE"],
}
for comp, usados in USADOS_SIN.items():
    for desc, clave, expl, patrones in SINTAXIS:
        if clave not in usados:
            continue
        rem = REMEDIO_SIN[comp].get(clave, REMEDIO_SIN[comp]["*"])
        error(comp, desc, rem, expl, *[("oracionSimple", p) for p in patrones])

# Análisis verbal y formas no personales.
error("LEN.VER.ANALISIS", "Confundes el tiempo verbal.", "LEN.VER.ANALISIS.G02",
      "La terminación marca el tiempo (-aba, pretérito imperfecto); haber + participio forma los compuestos.",
      ("analisisVerbal", r"^(Fíjate en la terminación|Las formas con)"), ("estatico", r"(?i)pretérito|presente|futuro|condicional"))
error("LEN.VER.ANALISIS", "Confundes indicativo y subjuntivo.", "LEN.VER.ANALISIS.G04",
      "El indicativo presenta hechos; el subjuntivo, deseos, dudas o posibilidades: «que yo cante».",
      ("analisisVerbal", r"^El subjuntivo"), ("estatico", r"(?i)subjuntivo|indicativo"))
error("LEN.VER.ANALISIS", "Confundes el aspecto perfecto y el imperfecto.", "LEN.VER.ANALISIS.G04",
      "Son perfectos los tiempos compuestos y el pretérito perfecto simple; el resto de simples, imperfectos.",
      ("analisisVerbal", r"^Son perfectos"))
error("LEN.VER.ANALISIS", "Confundes formas simples y compuestas.", "LEN.VER.ANALISIS.G04",
      "Es compuesta si lleva el auxiliar haber y un participio: he cantado, habrás comido.",
      ("analisisVerbal", r"^Es compuesta"))
error("LEN.VER.NOPERS", "Confundes formas simples y compuestas no personales.", "LEN.VER.NOPERS.G03",
      "Las compuestas llevan haber: haber cantado (infinitivo), habiendo cantado (gerundio).",
      ("formasNoPersonales", r"Las compuestas"))
error("LEN.VER.NOPERS", "Confundes infinitivo, gerundio y participio.", "LEN.VER.NOPERS.G01",
      "Infinitivo en -ar, -er, -ir; gerundio en -ando, -iendo; participio en -ado, -ido (o irregular).",
      ("formasNoPersonales", r"^El infinitivo acaba"))

# Historia de la literatura: siglo y movimiento.
for comp, rem in [("LEN.LIT.HIST", "LEN.LIT.HIST.G01"), ("LEN.LIT.UNIV", "LEN.LIT.UNIV.G02"), ("LEN.LIT.INF", "LEN.LIT.INF.G02")]:
    error(comp, "Sitúas la obra en el siglo equivocado.", rem,
          "El siglo XVI va de 1501 a 1600: el siglo es la centena siguiente al año (1605 → siglo XVII).",
          ("literatura", r"^El siglo [IVXL]+ va de"))
    if comp != "LEN.LIT.HIST":
        continue  # los movimientos solo se preguntan en la literatura española
    error(comp, "Confundes el movimiento literario de la obra.", "LEN.LIT.HIST.G03" if comp == "LEN.LIT.HIST" else rem,
          "Asocia cada obra a su periodo y comprueba que el año cae dentro de sus fechas.",
          ("literatura", r"^[A-ZÁÉÍÓÚ][^«]*: \d{3,4}–"))

# ---------------------------------------------------------------- MATEMÁTICAS

error("MAT.DIV.MCD", "Das el número menor como m.c.d. sin comprobarlo.", "MAT.DIV.MCD.G01",
      "El m.c.d. divide a todos los números: comprueba la división antes de darlo por bueno.",
      ("mcmMcd", r"^El menor número no siempre divide"))
error("MAT.DIV.MCD", "Confundes el m.c.d. con el m.c.m.", "MAT.DIV.MCD.G01",
      "m.c.d.: factores comunes con el menor exponente. m.c.m.: comunes y no comunes con el mayor.",
      ("mcmMcd", r"mínimo común múltiplo|Multiplicar los números"), ("estatico", r"."))

error("MAT.EST.CENTRAL", "Calculas mal el rango.", "MAT.EST.CENTRAL.G01",
      "El rango es el dato mayor menos el dato menor.", ("estadisticaBasica", r"^El rango es"), ("medidasCentrales", r"^El rango es"))
error("MAT.EST.CENTRAL", "Confundes la moda con el valor mayor.", "MAT.EST.CENTRAL.G01",
      "La moda es el dato que más se repite, sea grande o pequeño.", ("estadisticaBasica", r"^La moda es"), ("medidasCentrales", r"^La moda es"))
error("MAT.EST.CENTRAL", "Buscas la mediana sin ordenar los datos.", "MAT.EST.CENTRAL.G01",
      "Ordena los datos de menor a mayor; la mediana es el del centro (o la media de los dos centrales).",
      ("estadisticaBasica", r"ordenar los datos"), ("medidasCentrales", r"ordenar los datos"))
error("MAT.EST.CENTRAL", "Divides mal al calcular la media.", "MAT.EST.CENTRAL.G01",
      "La media es la suma de los datos dividida entre cuántos datos hay.",
      ("estadisticaBasica", r"^(La media se divide|Falta dividir)"), ("medidasCentrales", r"^(La media se divide|Falta dividir)"))

error("MAT.NUM.ORDEN", "Comparas decimales sin igualar las cifras decimales.", "MAT.NUM.ORDEN.G01",
      "Iguala las cifras decimales (0,5 = 0,50) y pasa las fracciones a decimal antes de comparar.",
      ("ordenarNumeros", r"^Iguala las cifras decimales"))

error("MAT.NUM.FRAOP", "Sumas fracciones sin buscar un denominador común.", "MAT.NUM.FRAOP.G01",
      "Para sumar o restar fracciones, primero se reducen a común denominador.",
      ("fraccionesOperar", r"^Para sumar fracciones"))
error("MAT.NUM.FRAOP", "Divides fracciones sin invertir la segunda.", "MAT.NUM.FRAOP.G03",
      "Dividir entre una fracción es multiplicar por su inversa: a/b : c/d = (a·d)/(b·c).",
      ("fraccionesOperar", r"^Para dividir fracciones"))
error("MAT.NUM.FRAOP", "Multiplicas fracciones de forma incorrecta.", "MAT.NUM.FRAOP.G02",
      "Se multiplican numerador por numerador y denominador por denominador.",
      ("fraccionesOperar", r"^Para multiplicar fracciones"))

error("MAT.NUM.FRAPROB", "Das lo gastado en vez de lo que queda.", "MAT.NUM.FRAPROB.G01",
      "Lee la pregunta: si piden lo que queda, resta lo gastado del total.",
      ("problemaFraccion", r"^Eso es lo que gasta"))
error("MAT.NUM.FRAPROB", "Olvidas restar uno de los gastos.", "MAT.NUM.FRAPROB.G01",
      "Resta cada gasto, uno detrás de otro, antes de dar el resultado.",
      ("problemaFraccion", r"^Te falta restar"))
error("MAT.NUM.FRAPROB", "Aplicas la segunda fracción al total, no al resto.", "MAT.NUM.FRAPROB.G02",
      "«De lo que queda» significa que la segunda fracción se calcula sobre el resto, no sobre el total.",
      ("problemaFraccion", r"^La segunda fracción se aplica"))

for comp, rem in [("MAT.OPE.JER", "MAT.OPE.JER.G01"), ("MAT.OPE.COMB", "MAT.OPE.COMB.G01")]:
    error(comp, "No respetas la jerarquía de las operaciones.", rem,
          "Primero paréntesis, después multiplicaciones y divisiones, y por último sumas y restas.",
          ("operacionesCombinadas", r"^Primero paréntesis"))
    error(comp, "Sumas fracciones sin buscar un denominador común.", rem,
          "Para sumar o restar fracciones, primero se reducen a común denominador.",
          ("operacionesCombinadas", r"^Para sumar fracciones"))

error("MAT.OPE.ECUAC", "Al pasar un término no le cambias el signo.", "MAT.OPE.ECUAC.G01",
      "Lo que suma pasa restando y lo que resta pasa sumando al otro miembro.",
      ("ecuacionLineal", r"cambia de signo"))
error("MAT.OPE.ECUAC", "Despejas mal el número que multiplica a la x.", "MAT.OPE.ECUAC.G01",
      "Si 3x = 12, el 3 que multiplica pasa dividiendo: x = 12 : 3.",
      ("ecuacionLineal", r"^Lo que multiplica"))
error("MAT.OPE.ECUAC", "Agrupas mal los términos con x.", "MAT.OPE.ECUAC.G02",
      "x es 1x: al agrupar, x + 2x = 3x.", ("ecuacionLineal", r"^El número también cuenta"))
error("MAT.OPE.ECUAC", "No multiplicas por todos los términos del paréntesis.", "MAT.OPE.ECUAC.G03",
      "El número de fuera multiplica a cada término de dentro: 2(x + 3) = 2x + 6.",
      ("ecuacionLineal", r"^Multiplica .* paréntesis"))

error("MAT.OPE.INCOG", "Te quedas en el primer paso de dos.", "MAT.OPE.INCOG.G02",
      "Cuando hay dos igualdades, el valor de la primera se usa en la segunda.",
      ("terminoDesconocido", r"^Ese es el valor de a"))
error("MAT.OPE.INCOG", "No usas la operación contraria para despejar.", "MAT.OPE.INCOG.G02",
      "La resta deshace la suma y la división deshace la multiplicación.",
      ("terminoDesconocido", r"^Para despejar"))

# Porcentajes: los mismos errores en las tres competencias, con su remedio.
PORCENTAJES = [  # (descripción, competencias donde aparece, regla, patrones)
    ("Te equivocas con la coma al calcular un porcentaje.", "CALC TOTAL VAR",
     "El 15 % son 15 de cada 100: multiplica por 15 y divide entre 100.",
     [r"^Revisa la coma decimal", r"^Has dividido entre el porcentaje", r"^Aquí .* ya es el"]),
    ("Calculas lo que queda en lugar del porcentaje pedido.", "CALC TOTAL",
     "Lee qué se pide: el 20 % de algo no es lo que queda tras quitar el 20 %.",
     [r"^Has calculado lo que queda", r"^Has usado el porcentaje que falta", r"^El precio rebajado es el"]),
    ("Sumas o restas los puntos del porcentaje como si fueran euros.", "TOTAL VAR",
     "Un 10 % no son 10 €: calcula primero cuánto es ese porcentaje de la cantidad.",
     [r"puntos del porcentaje"]),
    ("Confundes subir y bajar un porcentaje.", "VAR",
     "Una rebaja se resta del precio; un aumento se suma.",
     [r"^Has sumado la rebaja", r"^Has restado el aumento"]),
    ("Te quedas en la variación y no das el precio final.", "VAR",
     "Calcula la rebaja o el aumento y después réstalo o súmalo al precio inicial.",
     [r"^Esa es la rebaja", r"^Ese es solo el aumento"]),
    ("Aplicas el porcentaje sobre la cantidad equivocada.", "TOTAL",
     "El porcentaje se calcula sobre la cantidad inicial, no sobre el resultado.",
     [r"sobre el resultado, no sobre la cantidad inicial"]),
    ("Sumas los porcentajes sucesivos en lugar de encadenarlos.", "VAR",
     "La segunda variación se aplica sobre el precio ya modificado: multiplica los factores.",
     [r"sucesiv", r"segunda variación", r"^Quitar el .* es multiplicar"]),
]
for comp in ["MAT.POR.CALC", "MAT.POR.TOTAL", "MAT.POR.VAR"]:
    rem = comp + ".G01"
    for desc, donde, expl, patrones in PORCENTAJES:
        if comp.rsplit(".", 1)[1] not in donde.split():
            continue
        error(comp, desc, rem, expl, *[("porcentajeDe", p) for p in patrones])

error("MAT.POR.PROP", "Sumas la diferencia en lugar de multiplicar.", "MAT.POR.PROP.G01",
      "En la proporcionalidad se multiplica por la razón; no se suma ni se resta la diferencia.",
      ("reglaDeTres", r"(No se suma la diferencia|pero no se (suma|resta))"))
error("MAT.POR.PROP", "Confundes la proporcionalidad directa con la inversa.", "MAT.POR.PROP.G02",
      "Directa: si una cantidad aumenta, la otra también. Inversa: si una aumenta, la otra disminuye.",
      ("reglaDeTres", r"^Es proporcionalidad (directa|inversa)"))
error("MAT.POR.PROP", "Dejas la regla de tres a medias.", "MAT.POR.PROP.G01",
      "Multiplica en cruz y divide entre el tercer dato; si hay dos pasos, haz los dos.",
      ("reglaDeTres", r"^(Has multiplicado|Ese es el coste|Eso son los litros)"))

error("MAT.PRO.LAPLACE", "Das la probabilidad del suceso contrario.", "MAT.PRO.LAPLACE.G01",
      "Cuenta los casos favorables al suceso que se pregunta, no los del contrario.",
      ("probabilidadSimple", r"suceso contrario"))
error("MAT.PRO.LAPLACE", "Cuentas mal los casos posibles.", "MAT.PRO.LAPLACE.G01",
      "Probabilidad = casos favorables : casos posibles (todos los resultados).",
      ("probabilidadSimple", r"^Los casos posibles|no entre desfavorables"))

for comp, rem in [("MAT.ROM.LEER", "MAT.ROM.LEER.G01"), ("MAT.ROM.ESCR", "MAT.ROM.ESCR.G01")]:
    if comp == "MAT.ROM.LEER":
        error(comp, "Sumas el símbolo menor que va delante del mayor.", rem,
          "Un símbolo menor delante de uno mayor se resta: IV = 4, IX = 9, XL = 40, CM = 900.",
          ("romanos", r"^Un símbolo menor delante"))
        error(comp, "Te equivocas en el valor de una parte del número.", rem,
          "Lee por partes: millares, centenas, decenas y unidades (MCMXC = 1000 + 900 + 90).",
          ("romanos", r"^Revisa [IVXLCDM]+: vale"))
    error(comp, "Repites o restas símbolos de forma no permitida.", "MAT.ROM.ESCR.G01" if comp == "MAT.ROM.ESCR" else rem,
          "V, L y D no se repiten; I, X y C, como mucho tres veces; solo se resta I, X o C.",
          ("romanos", r"^V, L y D no se repiten|está bien escrito"))

for comp in ["MAT.UNI.LMC", "MAT.UNI.SUP", "MAT.UNI.VOL"]:
    rem = comp + ".G01"
    error(comp, "Operas con medidas sin pasarlas a la misma unidad.", rem,
          "Antes de sumar o comparar, pasa todas las medidas a la misma unidad.",
          ("conversionUnidades", r"^Has sumado los números sin pasarlos"))
    error(comp, "Das un salto de unidad de más o de menos.", rem,
          "Cuenta los escalones entre las dos unidades: cada uno multiplica o divide por 10 (100 o 1000 en superficie y volumen).",
          ("conversionUnidades", r"salto de (más|menos)"))
    error(comp, "Multiplicas cuando hay que dividir, o al revés.", rem,
          "Al pasar a una unidad menor se multiplica; a una mayor, se divide.",
          ("conversionUnidades", r"^Al pasar a una unidad menor"))
    if comp != "MAT.UNI.LMC":
        error(comp, "Usas saltos de 10 en superficie o volumen.", rem,
              "En superficie cada escalón es ×100; en volumen, ×1000.",
              ("conversionUnidades", r"^En (volumen|superficie), cada salto"))
    if comp != "MAT.UNI.SUP":
        error(comp, "Confundes las equivalencias de capacidad, volumen y masa.", rem,
              "1 dm³ = 1 l y 1 cm³ = 1 ml; 1 l de agua pesa 1 kg.",
              ("conversionUnidades", r"l de agua pesa|tienen unidades distintas|Revisa la equivalencia"))

error("MAT.UNI.TIEM", "No haces las llevadas de 60 en 60.", "MAT.UNI.TIEM.G01",
      "Cada 60 segundos son 1 minuto y cada 60 minutos, 1 hora.", ("sexagesimal", r"^Revisa las llevadas"))
error("MAT.UNI.TIEM", "Tratas horas y minutos como números decimales.", "MAT.UNI.TIEM.G01",
      "1 h 30 min no es 1,30 h sino 1,5 h: el tiempo va de 60 en 60.", ("sexagesimal", r"^El tiempo no es decimal"))
error("MAT.UNI.TIEM", "Dejas la conversión de tiempo a medias.", "MAT.UNI.TIEM.G02",
      "Pasa todo a la unidad más pequeña (minutos o segundos) y suma.", ("sexagesimal", r"^Te has quedado a medias"))
error("MAT.UNI.TIEM", "Calculas mal los intervalos que pasan la medianoche.", "MAT.UNI.TIEM.G03",
      "Cuenta hasta las 24:00 y suma lo que falta desde las 0:00.", ("sexagesimal", r"medianoche"))

error("MAT.UNI.ESC", "Olvidas pasar el resultado a la unidad pedida.", "MAT.UNI.ESC.G01",
      "La escala da centímetros: pásalos a metros o kilómetros si lo pide el enunciado.",
      ("escala", r"^Has dejado el resultado"))
error("MAT.UNI.ESC", "No pasas las distancias a la misma unidad.", "MAT.UNI.ESC.G02",
      "Mapa y realidad deben estar en la misma unidad (normalmente centímetros) antes de dividir.",
      ("escala", r"^(Revisa|Pasa|Las dos distancias)"))
error("MAT.UNI.ESC", "Multiplicas o divides por la escala al revés.", "MAT.UNI.ESC.G01",
      "Del mapa a la realidad se multiplica por la escala; de la realidad al mapa, se divide.",
      ("escala", r"^(En el mapa|En el plano|Para pasar de la realidad)"))

# ---------------------------------------------------------------- JUEGOS (Fase 05G, D-121)

# J46 «De evidencia a resumen» (LEN.COM.TEMA): las pistas del generador y los distractores estáticos.
error("LEN.COM.TEMA", "Confundes un dato concreto con la idea central.", "LEN.COM.TEMA.G01",
      "Un dato apoya la idea central; la idea central explica de qué trata el texto o por qué importa.",
      ("evidenciaResumen", r"^(Ese dato apoya|Busca la frase)"),
      ("estatico", r"(?i)es un detalle|contraargumento|símbolos"))
error("LEN.COM.TEMA", "Eliges un tema demasiado concreto.", "LEN.COM.TEMA.G02",
      "El tema cubre todo el texto: si solo nombra una parte, es demasiado concreto.",
      ("evidenciaResumen", r"^Ese tema es demasiado concreto"))
error("LEN.COM.TEMA", "Eliges un tema demasiado general.", "LEN.COM.TEMA.G02",
      "Si el tema serviría para muchos textos distintos, es demasiado amplio.",
      ("evidenciaResumen", r"^Ese tema es demasiado amplio"))

# J63 «Corta y compensa» (MAT.GEO.AREA).
error("MAT.GEO.AREA", "Sumas el hueco en vez de restarlo.", "MAT.GEO.AREA.G02",
      "El hueco no forma parte de la región pintada: su área se resta.",
      ("areaCompuesta", r"^¿Esa parte pertenece a la región pintada"), ("estatico", r"^¿Esa parte pertenece a la región pintada"))
error("MAT.GEO.AREA", "Calculas el perímetro en vez del área.", "MAT.GEO.AREA.G01",
      "El perímetro suma los lados; el área mide la superficie: base por altura en cada rectángulo.",
      ("areaCompuesta", r"^Has sumado los lados"), ("estatico", r"^Has sumado los lados"))
error("MAT.GEO.AREA", "Olvidas dividir entre 2 en triángulos y semicírculos.", "MAT.GEO.AREA.G03",
      "Triángulo: base × altura : 2. Semicírculo: la mitad de π × radio × radio.",
      ("areaCompuesta", r"^(El área del triángulo es|Es medio círculo)"), ("estatico", r"^(El área del triángulo es|Es medio círculo)"))
error("MAT.GEO.AREA", "Das el área en unidades lineales.", "MAT.GEO.AREA.G01",
      "Metros por metros dan metros cuadrados: el área va en m² o cm².",
      ("areaCompuesta", r"^Multiplicas metros por metros"), ("estatico", r"^Multiplicas metros por metros"))
error("MAT.GEO.AREA", "No conviertes las medidas mixtas a la misma unidad.", "MAT.GEO.AREA.G06",
      "Antes de multiplicar, pasa todas las medidas a metros (o todas a centímetros).",
      ("areaCompuesta", r"^Pasa todas las medidas a la misma unidad"), ("estatico", r"^Pasa todas las medidas a la misma unidad"))
error("MAT.GEO.AREA", "Calculas mal el área de alguna parte.", "MAT.GEO.AREA.G01",
      "En cada parte, toma la base y la altura de esa parte, no las de la figura entera.",
      ("areaCompuesta", r"^Revisa (qué dos medidas|la suma)"), ("estatico", r"^Revisa (qué dos medidas|la suma)"))
error("MAT.GEO.AREA", "Restas un hueco que la figura no tiene.", "MAT.GEO.AREA.G03",
      "Si la figura no tiene hueco, se divide en partes conocidas y se suman.",
      ("areaCompuesta", r"^Aquí no hay hueco que quitar"), ("estatico", r"^Aquí no hay hueco que quitar"))

# ---------------------------------------------------------------- LENGUA MANIPULATIVA (Fase 05H, D-128)

error("LEN.FOR.CLAS", "Confundes primitivas, derivadas, compuestas y parasintéticas.", "LEN.FOR.CLAS.G01",
      "Solo lexema: primitiva; con prefijo o sufijo: derivada; dos lexemas: compuesta; prefijo y sufijo a la vez: parasintética.",
      ("formacion", r"^Busca el lexema"))
error("LEN.LEX.CAMPO", "Metes en la familia palabras que solo se le parecen.", "LEN.LEX.CAMPO.G01",
      "Una familia léxica comparte el lexema y el significado: marrón no es de la familia de mar.",
      ("formacion", r"^Se parece por la forma"), ("estatico", r"."))
error("LEN.REC.FIG", "Confundes unos recursos literarios con otros.", "LEN.REC.FIG.G01",
      "Pregúntate qué hace el texto: comparar con nexo, identificar sin él, exagerar, repetir, dar vida a lo inanimado…",
      ("recursos", r"."))
error("LEN.CLA.JUST", "Confundes las clases de palabras.", "LEN.CLA.JUST.G02",
      "Mira si la palabra varía (sustantivo, adjetivo, determinante, pronombre, verbo) o no (adverbio, preposición, conjunción, interjección).",
      ("glosario", r"."))
error("LEN.LEX.POLI", "Confundes las relaciones de significado.", "LEN.LEX.POLI.G02",
      "Polisemia: una palabra con varios significados relacionados; homonimia: palabras distintas que coinciden en la forma.",
      ("glosario", r"."), ("estatico", r"."))
error("LEN.FOR.ESTR", "Confundes lexema, morfema y familia léxica.", "LEN.FOR.ESTR.G02",
      "El lexema aporta el significado; los morfemas, la información gramatical; la familia comparte el lexema.",
      ("glosario", r"."))
error("LEN.ORT.HIA", "Confundes los términos de sílabas y acentuación.", "LEN.ORT.HIA.G02",
      "Diptongo: dos vocales en una sílaba; hiato: en dos. Aguda, llana y esdrújula: acento en la última, la penúltima o la antepenúltima.",
      ("glosario", r"."))

# Lote 06 (05J): errores con remedio estático (tarjeta e ítems estáticos, sin plantilla ni patrones;
# se asignan a mano en los distractores). Explicaciones del ANEXO D de la dirección.
def estatico(id_, competencia, descripcion, explicacion, tarjeta, items):
    ERRORES.append({"id": id_, "competencia": competencia, "descripcion": descripcion,
                    "remedio": {"tipo": "remedioEstatico", "explicacion": explicacion, "tarjeta": tarjeta, "items": items}})

INFER = [f"LEN.COM.INFER.000{i}" for i in range(1, 5)]
SIN = [f"LEN.LEX.SIN.000{i}" for i in range(1, 8)]
estatico("ERR.LEN.COM.INFER.1", "LEN.COM.INFER", "Respondes sin buscar en el texto la pista que lo apoya",
         "Busca en el texto la frase que apoya tu respuesta: una inferencia siempre se puede justificar con el texto.", "LEN.COM.INFER.T01", INFER)
estatico("ERR.LEN.COM.INFER.2", "LEN.COM.INFER", "Confundes la causa con la consecuencia",
         "La causa explica por qué pasa algo; la consecuencia, lo que ocurre después. Fíjate en conectores como «por eso».", "LEN.COM.INFER.T01", INFER)
estatico("ERR.LEN.COM.INFER.3", "LEN.COM.INFER", "Eliges una oración que no responde a lo que se pregunta",
         "Relee la consigna: la oración elegida debe responder exactamente a lo que se pregunta.", "LEN.COM.INFER.T01", INFER)
estatico("ERR.LEN.LEX.SIN.1", "LEN.LEX.SIN", "Eliges un sinónimo de otra acepción de la palabra",
         "Un sinónimo solo vale si encaja en el sentido de la frase: «agua clara» es «agua transparente».", "LEN.LEX.SIN.T01", SIN)
estatico("ERR.LEN.LEX.SIN.2", "LEN.LEX.SIN", "Confundes la palabra con su contraria",
         "«Prolijo» significa largo en exceso; lo breve y claro es «conciso».", "LEN.LEX.SIN.T01", SIN)
estatico("ERR.LEN.LEX.SIN.3", "LEN.LEX.SIN", "Confundes sinonimia con familia léxica",
         "Los sinónimos comparten significado; las palabras de una familia léxica comparten lexema.", "LEN.LEX.SIN.T01", SIN)
estatico("ERR.LEN.LEX.DICC.1", "LEN.LEX.DICC", "No buscas el verbo por su infinitivo",
         "Los verbos se buscan en el diccionario por su infinitivo: «cantábamos» está en «cantar».", "LEN.LEX.DICC.T01",
         [f"LEN.LEX.DICC.000{i}" for i in range(1, 6)])
estatico("ERR.MAT.NUM.FRAEQ.1", "MAT.NUM.FRAEQ", "Sumas en lugar de multiplicar numerador y denominador",
         "Para obtener una fracción equivalente, multiplica o divide numerador y denominador por el mismo número; sumar no vale.", "MAT.NUM.FRAEQ.T01",
         [f"MAT.NUM.FRAEQ.000{i}" for i in range(1, 6)])

# Fase 05J: distractores del generador «tildeContexto» (LEN.ORT.CTX.G01, lote 06): la otra forma de la palabra.
# Texto de la dirección (anexo a la 05K, 0-bis.2), sin cambios.
error("LEN.ORT.CTX", "Eliges la palabra por cómo suena, sin comprobar qué significa en la frase.", "LEN.ORT.CTX.G01",
      "Hay palabras que suenan igual pero significan cosas distintas. Lee la frase entera, piensa qué quiere decir y elige la forma cuyo significado encaja.",
      ("tildeContexto", r"."), dificultad=2, direccion=True)

# Fase 05K §1: «Capas y sólidos» (MAT.GEO.VOL). Los 6 errores de la dirección y los de los pasos.
V = "volumen"
error("MAT.GEO.VOL", "Sumas las medidas en lugar de multiplicarlas.", "MAT.GEO.VOL.G02",
      "El volumen se obtiene multiplicando: largo · ancho · alto.", (V, r"^Has sumado las medidas"))
error("MAT.GEO.VOL", "Calculas el área de la base, no el volumen.", "MAT.GEO.VOL.G01",
      "El área de la base es una capa: multiplícala por la altura para tener todas las capas.", (V, r"^Eso es el área de la base"))
error("MAT.GEO.VOL", "Conviertes por 10 o por 100 entre unidades cúbicas.", "MAT.GEO.VOL.G03",
      "Entre unidades cúbicas el salto es de 1000: 1 m³ = 1000 dm³ y 1 dm³ = 1000 cm³.", (V, r"^Entre unidades cúbicas"))
error("MAT.GEO.VOL", "No pasas los dm³ (o cm³, m³) a litros.", "MAT.GEO.VOL.G03",
      "1 dm³ = 1 l: pasa el volumen a dm³ y tendrás los litros.", (V, r"^Te falta pasar el volumen a litros"))
error("MAT.GEO.VOL", "Usas el diámetro como si fuera el radio.", "MAT.GEO.VOL.G05",
      "El radio es la mitad del diámetro: divide entre 2 antes de calcular π · r².", (V, r"^Has usado el diámetro como radio"))
error("MAT.GEO.VOL", "No conviertes las medidas mixtas a la misma unidad.", "MAT.GEO.VOL.G06",
      "Antes de multiplicar, pasa todas las medidas a la misma unidad (a dm, si quieres litros).",
      (V, r"^Pasa todas las medidas a la misma unidad"))
error("MAT.GEO.VOL", "Usas la altura del depósito, no la del agua.", "MAT.GEO.VOL.G04",
      "El agua ocupa un ortoedro con la altura del agua, no con la del depósito.", (V, r"^Usa la altura del agua"))
# Fase 05L §0.6: texto de la dirección, sin cambios (VOL.8 y VOL.9).
error("MAT.GEO.VOL", "Das lo que baja el agua, no la altura que queda.", "MAT.GEO.VOL.G06",
      "Pasa los litros que se sacan a dm³, divide entre el área de la base para saber cuánto baja el agua y réstalo de la altura que tenía.",
      (V, r"^Eso es lo que baja el agua"), direccion=True)
error("MAT.GEO.VOL", "Te saltas una medida o multiplicas mal.", "MAT.GEO.VOL.G02",
      "Calcula primero el área de la base (largo · ancho) y después multiplícala por la altura. Comprueba que has usado las tres medidas.",
      (V, r"^Revisa (ese paso|la operación)"), direccion=True)
error("MAT.GEO.VOL", "Das el volumen en unidades lineales o cuadradas.", "MAT.GEO.VOL.G02",
      "El volumen va en unidades cúbicas (cm³, m³) o en litros.", (V, r"^Revisa la unidad"))

# Fase 05K §2: tipos de sucesos (MAT.PRO.SUCESOS).
S = "sucesos"
error("MAT.PRO.SUCESOS", "Incluyes resultados imposibles en el espacio muestral.", "MAT.PRO.SUCESOS.G01",
      "El espacio muestral solo tiene los resultados que pueden salir de verdad.", (S, r"no puede salir en este experimento"))
error("MAT.PRO.SUCESOS", "Olvidas resultados del espacio muestral.", "MAT.PRO.SUCESOS.G01",
      "Recorre el experimento entero: cada resultado posible cuenta, aunque se parezca a otro.", (S, r"^Falta «"))
error("MAT.PRO.SUCESOS", "Confundes sucesos seguros, posibles e imposibles.", "MAT.PRO.SUCESOS.G02",
      "Seguro: ocurre con todos los resultados. Imposible: con ninguno. Posible: solo con algunos.",
      (S, r"^«[^»]*» es (seguro|posible|imposible):"))
error("MAT.PRO.SUCESOS", "Tomas como contrario un suceso que deja resultados fuera.", "MAT.PRO.SUCESOS.G03",
      "El contrario reúne todos los resultados en que no ocurre el suceso, sin dejarse ninguno.", (S, r"no cubre todos los resultados"))
error("MAT.PRO.SUCESOS", "Tomas como contrario un suceso que comparte resultados.", "MAT.PRO.SUCESOS.G03",
      "El contrario no comparte ningún resultado con el suceso.", (S, r"puede ocurrir a la vez que A"))
error("MAT.PRO.SUCESOS", "Confundes sucesos compatibles e incompatibles.", "MAT.PRO.SUCESOS.G04",
      "Son compatibles si hay algún resultado en que ocurren los dos a la vez.", (S, r"son (in)?compatibles\.$"))

# Fase 05K §3: palabras variables e invariables (LEN.CLA.VAR).
# Fase 05L §0.6: explicaciones de la dirección, sin cambios.
error("LEN.CLA.VAR", "Confundes palabras variables e invariables.", "LEN.CLA.VAR.G01",
      "Prueba a cambiarla: ponla en plural, en femenino o, si es un verbo, en otra persona (canto, cantamos). Si no admite ningún cambio, es invariable.",
      ("palabrasVariables", r"^«[^»]*» es (in)?variable:"), direccion=True)
error("LEN.CLA.VAR", "Confundes en qué cambia cada clase de palabra.", "LEN.CLA.VAR.G02",
      "Sustantivos: varían en número (y algunos en género). Adjetivos, determinantes y pronombres: en género y número. Verbos: en persona y número (y también en tiempo y modo).",
      ("palabrasVariables", r"(varía en|no admite cambios)"), direccion=True)

# Fase 05K §4: el diccionario (LEN.LEX.DICC): lema y orden alfabético.
error("LEN.LEX.DICC", "Buscas la palabra tal como aparece, no por su forma de diccionario.", "LEN.LEX.DICC.G02",
      "Verbos en infinitivo; sustantivos en singular; adjetivos en masculino singular.",
      ("lema", r"^No se busca la forma tal como aparece|es otra forma de la misma palabra"))
error("LEN.LEX.DICC", "Ordenas ch y ll como si fueran letras aparte.", "LEN.LEX.DICC.G01",
      "Desde 2010, ch y ll se ordenan como c + h y l + l: «chocolate» va entre «cesta» y «cielo».",
      ("ordenAlfabetico", r"ch y ll no son letras aparte"))
error("LEN.LEX.DICC", "Colocas mal las palabras con ñ.", "LEN.LEX.DICC.G01",
      "La ñ es una letra propia: va después de la n y antes de la o.", ("ordenAlfabetico", r"la ñ va después de la n"))
error("LEN.LEX.DICC", "Crees que la tilde cambia el orden alfabético.", "LEN.LEX.DICC.G01",
      "Las tildes no cuentan al ordenar: «cámara» se ordena como «camara».", ("ordenAlfabetico", r"las tildes no cambian"))
error("LEN.LEX.DICC", "Ordenas solo por la primera letra.", "LEN.LEX.DICC.G01",
      "Si la primera letra coincide, mira la segunda, y así hasta la primera que cambie.", ("ordenAlfabetico", r"compara letra a letra"))

# Fase 05L §3: medidas de centralización (MAT.EST.CENTRAL). Los errores 1–4 ya existían (siguen con sus
# ids); 5–7 son los de la dirección que faltaban y 8–9, los que necesitan los distractores de la moda.
M = "medidasCentrales"
error("MAT.EST.CENTRAL", "Promedias los valores de la tabla sin tener en cuenta sus frecuencias.", "MAT.EST.CENTRAL.G05",
      "Multiplica cada valor por su frecuencia, suma los productos y divide entre el total de datos.",
      (M, r"^Has hecho la media de los valores sin tener en cuenta"))
error("MAT.EST.CENTRAL", "Con N par, tomas un dato central en vez de su media.", "MAT.EST.CENTRAL.G04",
      "Con un número par de datos, la mediana es la media de los dos centrales: súmalos y divide entre 2.",
      (M, r"^Con un número par de datos"))
error("MAT.EST.CENTRAL", "Divides entre los valores distintos, no entre el total de datos.", "MAT.EST.CENTRAL.G05",
      "La media se divide entre el número total de datos (N), aunque algunos valores se repitan.",
      (M, r"^Divides entre el número de valores distintos"))
error("MAT.EST.CENTRAL", "No ves que dos datos empatan y hay dos modas.", "MAT.EST.CENTRAL.G03",
      "Si dos datos se repiten las mismas veces, y más que los demás, hay dos modas.",
      (M, r"^Hay (dos modas|una sola moda)"))
error("MAT.EST.CENTRAL", "Das cuántas veces se repite el dato en vez del dato.", "MAT.EST.CENTRAL.G03",
      "La moda es el dato que más se repite; su frecuencia solo dice cuántas veces sale.",
      (M, r"^Das cuántas veces se repite"))
# Fase 07 §0.2: mediana desde una tabla (MAT.EST.CENTRAL.G07). El rango desde una tabla usa el .1.
error("MAT.EST.CENTRAL", "Buscas el centro de la tabla sin contar las frecuencias.", "MAT.EST.CENTRAL.G07",
      "Cada valor cuenta tantas veces como sale: acumula las frecuencias y busca el puesto central.",
      (M, r"^Has buscado el centro de la tabla"))
error("MAT.EST.CENTRAL", "Das la posición del centro en vez del dato que la ocupa.", "MAT.EST.CENTRAL.G07",
      "El puesto central dice dónde mirar; la mediana es el valor que ocupa ese puesto.",
      (M, r"^Das la posición del dato central"))

# Fase 05L §2: «Datos vivos» (MAT.EST.FREC). Los 6 de la dirección.
FR = "frecuencias"
error("MAT.EST.FREC", "Divides al revés: el total entre la frecuencia.", "MAT.EST.FREC.G02",
      "La frecuencia relativa es la absoluta entre el total: fr = f ÷ N.", (FR, r"^Has dividido al revés"))
error("MAT.EST.FREC", "Te dejas datos en el recuento o cuentas uno dos veces.", "MAT.EST.FREC.G01",
      "Cuenta cada ficha una sola vez y comprueba al final que el recuento suma el total.", (FR, r"^Revisa el recuento"))
error("MAT.EST.FREC", "Tus frecuencias relativas no suman 1.", "MAT.EST.FREC.G03",
      "Las relativas suman 1, los porcentajes 100 y los ángulos 360°: compruébalo al final.",
      (FR, r"^Las frecuencias relativas suman 1"))
error("MAT.EST.FREC", "Confundes el decimal y el porcentaje: falta × 100 o ÷ 100.", "MAT.EST.FREC.G03",
      "Del decimal al porcentaje, multiplica por 100; del porcentaje al decimal, divide entre 100.",
      (FR, r"^(Eso es el decimal|Pasa el porcentaje a decimal)"))
error("MAT.EST.FREC", "Calculas sobre otra categoría o una sola fila, no sobre el total.", "MAT.EST.FREC.G05",
      "La frecuencia relativa y el porcentaje se calculan siempre sobre el total de datos.",
      (FR, r"^(Calcula sobre el total|Usa los totales)"))
error("MAT.EST.FREC", "Multiplicas por 100 en vez de por 360 en los sectores.", "MAT.EST.FREC.G06",
      "El círculo entero son 360°: ángulo = fr · 360° (y al revés, divide entre 360).",
      (FR, r"^En los sectores el total son 360"))

SALIDA.write_text(json.dumps({"version": 1, "errores": ERRORES}, ensure_ascii=False, indent=1) + "\n")
print(f"{len(ERRORES)} errores en {len({e['competencia'] for e in ERRORES})} competencias → {SALIDA.relative_to(RAIZ)}")
