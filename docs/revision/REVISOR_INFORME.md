# Informe del revisor de preguntas

Generado por `tools/revisor/revisar.py` el 2026-12-01. Volcado: 182200 ítems generados (200 semillas × 6 niveles de 152 plantillas) y 135 ítems estáticos; 108 sesiones diarias simuladas. Origen del volcado: motor Swift compilado en Linux. Umbrales: `tools/revisor/umbrales.json`.

## Resumen

De las **147 plantillas aprobadas**: **17 en verde**, **28 en ámbar** y **102 en rojo**. Las 5 en borrador: 2 en ámbar, 3 en rojo.

**El comprobador (`tools/revisor/comprobar.py`) falla hoy:** hay 102 plantillas aprobadas en rojo. Según la regla del encargo, no pueden seguir aprobadas hasta que la dirección decida (corregir, pasar a borrador o ajustar un umbral).

De esas 102, **65 están en rojo solo por la diversidad de esqueletos (B2)**: son ejercicios de práctica con una sola redacción en los que cambian los números o la palabra del banco, que el umbral del encargo (rojo por debajo de 0,10 esqueletos por ítem) cuenta como casi duplicados. Las otras 37 tienen además algún problema de validez, repetición, pistas o dificultad.

Criterios que ponen en rojo alguna plantilla aprobada: Diversidad de esqueletos / cobertura del banco (B2) en 75, Respuesta correcta repetida (B3) en 21, Banco repetido en una ronda de 10 (B5) en 16, Progresión de dificultad 1→6 (D) en 4, Pistas graduadas que no regalan la respuesta (E3) en 3.  
En ámbar: B1 en 71, D en 60, B3 en 35, E2 en 13, E6 en 6, E3 en 5, B2 en 4, C2 en 3, F1 en 3, B5 en 2.

### Los 10 problemas más importantes

Ordenados por gravedad (rojo pesa 3, ámbar 1) × peso del criterio × (1 + preguntas oficiales de la competencia en el plano). Como mucho tres por criterio.

1. 🔴 **LEN.LIT.HIST.G01** (LEN.LIT.HIST) · E3 Pistas graduadas que no regalan la respuesta: la última pista contiene la respuesta en 146 de 1200 ítems (12%); una sola pista (no hay gradación posible)  
   Ejemplo: `LEN.LIT.HIST.G01@d1#0` «¿De qué siglo es «Entremeses», de Miguel de Cervantes?» → **Siglo XVII** [Siglo XV · Siglo XX · Siglo XIV · Siglo XVII] — pistas: «El siglo XVII va de 1601 a 1700: suma uno a las centenas del año.»  
   Recomendación: Reescribir la última pista para que guíe sin dar la respuesta.
2. 🔴 **LEN.LIT.HIST.G01** (LEN.LIT.HIST) · B3 Respuesta correcta repetida: nivel 2: «Siglo XX» es la correcta en el 64% de los ítems (límite 15%)  
   Ejemplo: `LEN.LIT.HIST.G01@d2#1` «¿De qué siglo es «Los intereses creados», de Jacinto Benavente?» → **Siglo XX** [Siglo XVII · Siglo XX · Siglo XVIII]  
   Recomendación: Equilibrar las respuestas posibles del generador en ese nivel.
3. 🔴 **LEN.SIN.COMPL.G03** (LEN.SIN.COMPL) · E3 Pistas graduadas que no regalan la respuesta: la última pista contiene la respuesta en 844 de 1200 ítems (70%); una sola pista (no hay gradación posible)  
   Ejemplo: `LEN.SIN.COMPL.G03@d1#1` «¿Qué función cumple «El cocinero» en «El cocinero pinta la caja»?» → **Sujeto** [CC de modo · Complemento indirecto · CC de lugar · Sujeto] — pistas: «El sujeto concuerda en número y persona con el verbo.»  
   Recomendación: Reescribir la última pista para que guíe sin dar la respuesta.
4. 🔴 **LEN.COM.RESU.G01** (LEN.COM.RESU) · D Progresión de dificultad 1→6: complejidad del generador (banco fijo): sin subida real del nivel 1 al 6 (la otra medida tampoco sube)  
   Ejemplo: `LEN.COM.RESU.G01@d6#0` «Resume «Las abejas» en una o dos frases con tus palabras.» → **Las abejas viven en colmenas organizadas y, además de producir miel, polinizan las plantas, por lo que su desaparición amenazaría muchos de nuestros alimentos.**  
   Recomendación: Revisar la tabla de niveles del generador para que la dificultad no baje.
5. 🔴 **LEN.LIT.HIST.G04** (LEN.LIT.HIST) · B5 Banco repetido en una ronda de 10: 38 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:fabulas morales en LEN.LIT.HIST.G04@d1#12, LEN.LIT.HIST.G04@d1#18)  
   Recomendación: Impedir que una ronda repita la misma entrada del banco (huella por entrada, como en fraseHueco).
6. 🔴 **estático:LEN.COM.RESU** (LEN.COM.RESU) · B3 Respuesta correcta repetida: nivel 2: «Las abejas viven en colmenas organizadas < Cada grupo (reina» es la correcta en el 50% de los ítems (límite 15%)  
   Ejemplo: `LEN.COM.RESU.0001` «Ordena las ideas del texto para resumirlo.» → **Las abejas viven en colmenas organizadas < Cada grupo (reina, obreras, zánganos) tiene una función < Polinizan las plantas al ir de flor en flor < Su desaparici** [Las abejas viven en colmenas organizadas · Cada grupo (reina, obreras, zánganos) tiene una función · Polinizan las plantas al ir de flor en flor · Su desaparición pondría en riesgo nuestros alimentos]  
   Recomendación: Equilibrar las respuestas posibles del generador en ese nivel.
7. 🔴 **LEN.SIN.COMPL.G03** (LEN.SIN.COMPL) · B3 Respuesta correcta repetida: nivel 1: «Sujeto» es la correcta en el 52% de los ítems (límite 15%)  
   Ejemplo: `LEN.SIN.COMPL.G03@d1#1` «¿Qué función cumple «El cocinero» en «El cocinero pinta la caja»?» → **Sujeto** [CC de modo · Complemento indirecto · CC de lugar · Sujeto]  
   Recomendación: Equilibrar las respuestas posibles del generador en ese nivel.
8. 🔴 **estático:LEN.COM.INFER** (LEN.COM.INFER) · A3 Distractores con error típico: distractor sin error típico: 2 ítems  
   Ejemplo: `LEN.COM.INFER.0002` «En el poema, «no hay camino, / sino estelas en la mar» quiere decir que…» → **lo vivido no deja un camino fijo que se pueda repetir** [lo vivido no deja un camino fijo que se pueda repetir · el mar es un lugar peligroso para los caminantes que viajan · solo quien navega conoce el verdadero camino de la vida · los caminos de tierra son mejores que las rutas del mar] — «el mar es un lugar peligroso para los caminantes que viajan»  
   Recomendación: Añadir el error típico que delata cada distractor o un patrón de detección en errores.json.
9. 🔴 **estático:LEN.LEX.CTX** (LEN.LEX.CTX) · A3 Distractores con error típico: distractor sin error típico: 3 ítems  
   Ejemplo: `LEN.LEX.CTX.0001` ««Tras la tormenta, el río se desbordó e inundó los campos». «Desbordó» significa…» → **salió de su cauce** [salió de su cauce · se secó · cambió de color] — «se secó»  
   Recomendación: Añadir el error típico que delata cada distractor o un patrón de detección en errores.json.
10. 🔴 **LEN.SIN.COMPL.G03** (LEN.SIN.COMPL) · B5 Banco repetido en una ronda de 10: 62 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:las profesoras en LEN.SIN.COMPL.G03@d1#31, LEN.SIN.COMPL.G03@d1#33)  
   Recomendación: Impedir que una ronda repita la misma entrada del banco (huella por entrada, como en fraseHueco).

## Problemas globales

- **Errores típicos que no usa ninguna plantilla (A4):** 9 de 157. De ellos, 9 los usan solo ítems estáticos y 0 no los usa nada: ninguno.
  - Solo en estáticos: `ERR.LEN.COM.INFER.1`, `ERR.LEN.COM.INFER.2`, `ERR.LEN.COM.INFER.3`, `ERR.LEN.LEX.DICC.1`, `ERR.LEN.LEX.SIN.1`, `ERR.LEN.LEX.SIN.2`, `ERR.LEN.LEX.SIN.3`, `ERR.LEN.ORT.HIA.1`, `ERR.MAT.NUM.FRAEQ.1`.
- **Plantillas cuya competencia no aparece en `equivalencias.json` (C1):** 36: LEN.COM.TEMA (LEN.COM.TEMA.G01), LEN.COM.TEMA (LEN.COM.TEMA.G02), LEN.COM.TEMA (LEN.COM.TEMA.G03), LEN.FOR.COMP (LEN.FOR.COMP.G01), LEN.FOR.ESTR (LEN.FOR.ESTR.G01), LEN.FOR.ESTR (LEN.FOR.ESTR.G02), LEN.FOR.ESTR (LEN.FOR.ESTR.G03), LEN.LIT.GEN (LEN.LIT.GEN.G01), LEN.LIT.GEN (LEN.LIT.GEN.G02), LEN.LIT.GEN (LEN.LIT.GEN.G03), LEN.LIT.INF (LEN.LIT.INF.G01), LEN.LIT.INF (LEN.LIT.INF.G02), LEN.LIT.INF (LEN.LIT.INF.G03), LEN.LIT.UNIV (LEN.LIT.UNIV.G01), LEN.LIT.UNIV (LEN.LIT.UNIV.G02), LEN.LIT.UNIV (LEN.LIT.UNIV.G03), LEN.ORT.CTX (LEN.ORT.CTX.G01), LEN.ORT.HIA (LEN.ORT.HIA.G01), LEN.ORT.HIA (LEN.ORT.HIA.G02), LEN.ORT.PQ (LEN.ORT.PQ.G01), LEN.ORT.PQ (LEN.ORT.PQ.G02), LEN.SIN.CLASE (LEN.SIN.CLASE.G01), LEN.SIN.CLASE (LEN.SIN.CLASE.G02), LEN.SIN.CLASE (LEN.SIN.CLASE.G03), LEN.VER.NOPERS (LEN.VER.NOPERS.G01), LEN.VER.NOPERS (LEN.VER.NOPERS.G02), LEN.VER.NOPERS (LEN.VER.NOPERS.G03), LEN.VER.NOPERS (LEN.VER.NOPERS.G04), LEN.VER.NOPERS (LEN.VER.NOPERS.G05), MAT.NUM.FRAREP (MAT.NUM.FRAREP.G01), MAT.OPE.ECUAC (MAT.OPE.ECUAC.G01), MAT.OPE.ECUAC (MAT.OPE.ECUAC.G02), MAT.OPE.ECUAC (MAT.OPE.ECUAC.G03), MAT.POR.TOTAL (MAT.POR.TOTAL.G01), MAT.UNI.SUP (MAT.UNI.SUP.G01), MAT.UNI.VOL (MAT.UNI.VOL.G01).
- **Ítems idénticos en dos plantillas (B1):** 6258 en 186 pares: MAT.UNI.ESC.G01 = MAT.UNI.ESC.G02 (360); LEN.VER.NOPERS.G03 = LEN.VER.NOPERS.G04 (337); LEN.ORT.AGU.G01 = LEN.ORT.AGU.G02 (295); LEN.VER.ANALISIS.G04 = LEN.VER.ANALISIS.G05 (187); LEN.VER.ANALISIS.G02 = LEN.VER.ANALISIS.G03 (184); LEN.VER.ANALISIS.G04 = LEN.VER.ANALISIS.G06 (175); LEN.VER.ANALISIS.G01 = LEN.VER.ANALISIS.G02 (172); LEN.VER.ANALISIS.G01 = LEN.VER.ANALISIS.G03 (165); LEN.VER.ANALISIS.G05 = LEN.VER.ANALISIS.G06 (158); MAT.POR.CALC.G01 = MAT.POR.CALC.G02 (133); MAT.OPE.ECUAC.G01 = MAT.OPE.ECUAC.G02 (101); MAT.OPE.ECUAC.G01 = MAT.OPE.ECUAC.G02 = MAT.OPE.ECUAC.G03 (100).
- **Variedad en la sesión diaria (F2):** 108 sesiones simuladas con el constructor real (`ConstructorSesion`, usuario nuevo sin repasos ni remedios; el plan se rota para cambiar la competencia en curso). 33 incumplen «máx. 3 seguidos del mismo esqueleto y máx. 5 del mismo patrón».
  - lengua, 22 ítems, semilla 1 (en curso LEN.SIN.CLASE): 3 seguidos del mismo esqueleto, 6 seguidos del patrón «clasificar». Secuencia: LEN.SIN.CLASE·eleccion → LEN.SIN.CLASE·eleccion → LEN.SIN.CLASE·eleccion → LEN.ORT.HIA·eleccion → LEN.ORT.HIA·Glosario → LEN.ORT.HIA·Glosario → LEN.ORT.PQ·eleccion → LEN.ORT.CTX·eleccion → LEN.ORT.CTX·eleccion → LEN.ORT.CTX·eleccion → LEN.VER.NOPERS·clasificar → LEN.VER.NOPERS·clasificar
  - matematicas, 8 ítems, semilla 1 (en curso MAT.NUM.FRAOP): 2 seguidos del mismo esqueleto, 6 seguidos del patrón «numerico». Secuencia: MAT.NUM.FRAOP·numerico → MAT.NUM.FRAOP·numerico → MAT.NUM.FRAOP·numerico → MAT.ROM.LEER·numerico → MAT.ROM.LEER·numerico → MAT.ROM.LEER·numerico → MAT.ROM.ESCR·construir → MAT.ROM.ESCR·construir
  - matematicas, 15 ítems, semilla 1 (en curso MAT.POR.VAR): 3 seguidos del mismo esqueleto, 6 seguidos del patrón «numerico». Secuencia: MAT.POR.VAR·numerico → MAT.POR.VAR·numerico → MAT.POR.VAR·numerico → MAT.NUM.FRAEQ·fraccionBarras → MAT.NUM.FRAEQ·fraccionBarras → MAT.DIV.MCD·numerico → MAT.DIV.MCD·numerico → MAT.DIV.MCD·numerico → MAT.OPE.JER·numerico → MAT.OPE.JER·numerico → MAT.OPE.JER·numerico → MAT.PRO.SUCESOS·marcarTexto
  - matematicas, 22 ítems, semilla 1 (en curso MAT.UNI.SUP): 3 seguidos del mismo esqueleto, 9 seguidos del patrón «numerico». Secuencia: MAT.UNI.SUP·numerico → MAT.UNI.SUP·numerico → MAT.UNI.SUP·numerico → MAT.UNI.VOL·numerico → MAT.UNI.VOL·numerico → MAT.UNI.VOL·numerico → MAT.POR.TOTAL·numerico → MAT.POR.TOTAL·numerico → MAT.POR.TOTAL·numerico → MAT.NUM.FRAREP·fraccionBarras → MAT.NUM.FRAREP·fraccionBarras → MAT.OPE.ECUAC·numerico
  - lengua, 15 ítems, semilla 2 (en curso LEN.ORT.PQ): 3 seguidos del mismo esqueleto, 6 seguidos del patrón «clasificar». Secuencia: LEN.ORT.PQ·eleccion → LEN.ORT.CTX·eleccion → LEN.ORT.CTX·eleccion → LEN.ORT.CTX·eleccion → LEN.VER.NOPERS·clasificar → LEN.VER.NOPERS·clasificar → LEN.VER.NOPERS·clasificar → LEN.LIT.GEN·clasificar → LEN.LIT.GEN·clasificar → LEN.LIT.GEN·clasificar → LEN.LIT.UNIV·emparejar → LEN.LIT.UNIV·emparejar
  - matematicas, 8 ítems, semilla 2 (en curso MAT.DIV.MCD): 3 seguidos del mismo esqueleto, 6 seguidos del patrón «numerico». Secuencia: MAT.DIV.MCD·numerico → MAT.DIV.MCD·numerico → MAT.DIV.MCD·numerico → MAT.OPE.JER·numerico → MAT.OPE.JER·numerico → MAT.OPE.JER·numerico → MAT.PRO.SUCESOS·marcarTexto → MAT.PRO.SUCESOS·marcarTexto

### Andamiaje por competencia del Camino (E1 y E4)

Peldaños con plantillas aprobadas y ayudas medias por peldaño (pistas + ejemplo resuelto en los peldaños 1–2). Los ítems estáticos no cuentan aquí. «Retirada» = las ayudas no suben de un peldaño al siguiente.

| Competencia | Peldaños | Faltan | Ayudas por peldaño | Retirada |
|---|---|---|---|---|
| LEN.SIN.SUJPRED Sujeto y predicado | 1, 2, 3, 4, 5 | — | p1: 1.0 · p2: 1.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| LEN.SIN.COMPL Complementos del verbo | 1, 2, 3, 4, 5 | — | p1: 2.0 · p2: 3.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | **no** |
| LEN.SIN.SINT Sintagmas y núcleo | — | sin plantillas aprobadas | — | — |
| LEN.SIN.MODAL Tipos de oración por la intención | — | sin plantillas aprobadas | — | — |
| LEN.SIN.CLASE Clases de oración | 2, 3, 5 | 1, 4 | p2: 2.0 · p3: 0.0 · p5: 0.0 | sí |
| LEN.SIN.COMP La oración compuesta | — | sin plantillas aprobadas | — | — |
| LEN.ORT.AGU Agudas, llanas y esdrújulas | 1, 2, 3 | 4, 5 | p1: 1.0 · p2: 0.92 · p3: 0.0 · p4: 0.0 | sí |
| LEN.ORT.DIA Tilde diacrítica | 1, 2, 4, 5 | 3 | p1: 1.0 · p2: 0.5 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| LEN.ORT.HIA Diptongo, hiato y tilde | 1, 2 | 3, 4, 5 | p1: 0.5 · p2: 0.25 · p3: 0.0 · p4: 0.0 | sí |
| LEN.ORT.PQ Por qué, porque, porqué y por que | 1, 2, 3 | 4, 5 | p1: 1.0 · p2: 0.5 · p3: 0.0 · p4: 0.0 | sí |
| LEN.ORT.HOM Homófonos frecuentes | 1, 2, 3, 4, 5 | — | p1: 1.0 · p2: 0.44 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| LEN.ORT.LET Uso de letras | — | sin plantillas aprobadas | — | — |
| LEN.ORT.PUNT Signos de puntuación | — | sin plantillas aprobadas | — | — |
| LEN.ORT.MAY Mayúsculas | — | sin plantillas aprobadas | — | — |
| LEN.ORT.CTX Tilde que cambia el significado | 2 | 1, 3, 4, 5 | p2: 0.0 | sí |
| LEN.CLA.VAR Palabras variables | 2, 3 | 1, 4, 5 | p2: 1.0 · p3: 0.0 | sí |
| LEN.CLA.INV Palabras invariables | — | sin plantillas aprobadas | — | — |
| LEN.CLA.ADJGRAD Grados del adjetivo | — | sin plantillas aprobadas | — | — |
| LEN.CLA.JUST Justificar la categoría | 1, 2, 3 | 4, 5 | p1: 0.0 · p2: 0.0 · p3: 0.0 | sí |
| LEN.VER.ANALISIS Análisis de formas verbales | 1, 2, 3, 4, 5 | — | p1: 2.0 · p2: 2.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| LEN.VER.NOPERS Formas no personales | 1, 2, 3, 4, 5 | — | p1: 1.0 · p2: 1.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| LEN.VER.IRREG Verbos irregulares | — | sin plantillas aprobadas | — | — |
| LEN.VER.VOZ Voz activa y pasiva | — | sin plantillas aprobadas | — | — |
| LEN.LIT.GEN Géneros y subgéneros literarios | 1, 3, 5 | 2, 4 | p1: 1.0 · p3: 0.0 · p5: 0.0 | sí |
| LEN.LIT.OBRA Elementos de la obra literaria | — | sin plantillas aprobadas | — | — |
| LEN.LIT.HIST Historia de la literatura española | 1, 2, 3, 5 | 4 | p1: 1.0 · p2: 1.0 · p3: 0.0 · p5: 0.0 | sí |
| LEN.LIT.UNIV Literatura universal | 2, 3, 5 | 1, 4 | p2: 1.0 · p3: 0.0 · p5: 0.0 | sí |
| LEN.LIT.INF Literatura infantil y juvenil | 2, 3, 4 | 1, 5 | p2: 1.0 · p3: 0.0 · p4: 0.0 | sí |
| LEN.LIT.POP Refranes, greguerías y literatura popular | — | sin plantillas aprobadas | — | — |
| LEN.COM.SITU Elementos de la comunicación | 1 | 2, 3, 4, 5 | p1: 1.0 | sí |
| LEN.COM.TEMA Tema e idea principal | 1, 2, 3 | 4, 5 | p1: 1.0 · p2: 1.0 · p3: 0.0 | sí |
| LEN.COM.RESU El resumen | 2, 3 | 1, 4, 5 | p2: 0.5 · p3: 0.0 · p4: 0.0 | sí |
| LEN.COM.INFER Inferencias y sentido | 2 | 1, 3, 4, 5 | p2: 0.0 · p3: 0.0 | sí |
| LEN.COM.TIPO Tipos de texto | 1 | 2, 3, 4, 5 | p1: 1.0 · p2: 0.0 · p3: 0.0 · p4: 0.0 | sí |
| LEN.COM.PROP Coherencia, cohesión y adecuación | 3 | 1, 2, 4, 5 | p3: 0.0 | sí |
| LEN.COM.GEN Géneros discursivos | 2 | 1, 3, 4, 5 | p2: 0.0 | sí |
| LEN.REC.FIG Identificar recursos literarios | 2, 3 | 1, 4, 5 | p2: 1.0 · p3: 0.0 | sí |
| LEN.REC.DEF Definir recursos literarios | 1, 3 | 2, 4, 5 | p1: 0.0 · p3: 0.0 | sí |
| LEN.MET.MED Medida del verso | — | sin plantillas aprobadas | — | — |
| LEN.MET.RIMA Rima consonante y asonante | — | sin plantillas aprobadas | — | — |
| LEN.MET.ESTR Estrofas | — | sin plantillas aprobadas | — | — |
| LEN.LEX.SIN Sinónimos y antónimos | 1 | 2, 3, 4, 5 | p1: 1.0 · p2: 0.5 · p3: 0.0 · p4: 0.0 | sí |
| LEN.LEX.POLI Polisemia, homonimia y paronimia | 1, 2 | 3, 4, 5 | p1: 0.5 · p2: 0.25 · p3: 0.0 · p4: 0.0 | sí |
| LEN.LEX.CAMPO Campo semántico y familia léxica | 1, 2 | 3, 4, 5 | p1: 1.0 · p2: 0.75 · p3: 0.0 · p4: 0.0 | sí |
| LEN.LEX.CTX Significado en contexto | 2 | 1, 3, 4, 5 | p2: 1.0 · p3: 0.0 | sí |
| LEN.LEX.DICC El diccionario | 1, 2 | 3, 4, 5 | p1: 1.0 · p2: 0.5 · p3: 0.0 · p4: 0.0 | sí |
| LEN.LEX.REG Registros, préstamos y extranjerismos | 2 | 1, 3, 4, 5 | p2: 0.0 · p3: 0.0 | sí |
| LEN.LEX.DEN Denotación y connotación | 3 | 1, 2, 4, 5 | p3: 0.0 | sí |
| LEN.LEX.FRAS Frases hechas | 2 | 1, 3, 4, 5 | p2: 0.0 | sí |
| LEN.FOR.ESTR Lexema y morfemas | 1, 2, 3 | 4, 5 | p1: 0.0 · p2: 0.0 · p3: 0.0 | sí |
| LEN.FOR.DER Prefijos y sufijos | 2 | 1, 3, 4, 5 | p2: 1.0 | sí |
| LEN.FOR.COMP Composición | 2 | 1, 3, 4, 5 | p2: 1.0 | sí |
| LEN.FOR.CLAS Primitivas, derivadas, compuestas y parasintéticas | 1, 3 | 2, 4, 5 | p1: 1.0 · p3: 0.0 | sí |
| LEN.FOR.SIGL Siglas, acrónimos y abreviaturas | — | sin plantillas aprobadas | — | — |
| LEN.HAB.ORIG Origen y evolución del español | — | sin plantillas aprobadas | — | — |
| LEN.HAB.RAE La RAE y la norma | — | sin plantillas aprobadas | — | — |
| LEN.HAB.LENESP Lenguas y variedades de España | — | sin plantillas aprobadas | — | — |
| LEN.HAB.SIGNOS Lenguas de signos y comunicación accesible | — | sin plantillas aprobadas | — | — |
| LEN.HAB.NODISC Lenguaje no discriminatorio | — | sin plantillas aprobadas | — | — |
| MAT.UNI.LMC Longitud, masa y capacidad | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.UNI.SUP Unidades de superficie | 3 | 1, 2, 4, 5 | p3: 0.0 | sí |
| MAT.UNI.VOL Volumen y capacidad | 3 | 1, 2, 4, 5 | p3: 0.0 | sí |
| MAT.UNI.TIEM Tiempo y sistema sexagesimal | 2, 3, 4 | 1, 5 | p2: 2.0 · p3: 0.0 · p4: 0.0 | sí |
| MAT.UNI.ESC Escalas | 3, 4 | 1, 2, 5 | p3: 0.0 · p4: 0.0 | sí |
| MAT.UNI.ANG Medida de ángulos | — | sin plantillas aprobadas | — | — |
| MAT.UNI.ESTIM Estimación de medidas | — | sin plantillas aprobadas | — | — |
| MAT.GEO.CLAS Figuras planas | — | sin plantillas aprobadas | — | — |
| MAT.GEO.CUER Cuerpos geométricos | — | sin plantillas aprobadas | — | — |
| MAT.GEO.ANG Ángulos | — | sin plantillas aprobadas | — | — |
| MAT.GEO.PER Perímetros | — | sin plantillas aprobadas | — | — |
| MAT.GEO.AREA Áreas | 1, 2, 3, 4, 5 | — | p1: 2.0 · p2: 2.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| MAT.GEO.VOL Volúmenes | 1, 2, 3, 4, 5 | — | p1: 2.0 · p2: 2.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| MAT.GEO.CART Coordenadas cartesianas | — | sin plantillas aprobadas | — | — |
| MAT.GEO.MOV Giros, traslaciones y simetrías | — | sin plantillas aprobadas | — | — |
| MAT.GEO.SEMEJ Semejanza | — | sin plantillas aprobadas | — | — |
| MAT.POR.CALC Tanto por ciento de una cantidad | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.POR.TOTAL Total a partir de una parte y su porcentaje | 3 | 1, 2, 4, 5 | p3: 0.0 | sí |
| MAT.POR.VAR Aumentos y descuentos porcentuales | 3, 4 | 1, 2, 5 | p3: 0.0 · p4: 0.0 | sí |
| MAT.POR.PROP Proporcionalidad directa | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.POR.FIN Educación financiera | — | sin plantillas aprobadas | — | — |
| MAT.NUM.FRAREP Representar fracciones | 1 | 2, 3, 4, 5 | p1: 1.0 · p2: 1.0 · p3: 0.0 | sí |
| MAT.NUM.FRAEQ Fracciones equivalentes | 2 | 1, 3, 4, 5 | p2: 1.0 · p3: 0.0 · p4: 0.0 | sí |
| MAT.NUM.ORDEN Ordenar fracciones y decimales | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.NUM.FRAOP Operaciones con fracciones | 2, 3, 4 | 1, 5 | p2: 2.0 · p3: 0.0 · p4: 0.0 | sí |
| MAT.NUM.FRAPROB Problemas con fracciones | 3, 4 | 1, 2, 5 | p3: 0.0 · p4: 0.0 | sí |
| MAT.NUM.TIPOS Tipos de números | — | sin plantillas aprobadas | — | — |
| MAT.NUM.VALPOS Valor posicional y redondeo | — | sin plantillas aprobadas | — | — |
| MAT.NUM.EQUIV Fracción, decimal y porcentaje | — | sin plantillas aprobadas | — | — |
| MAT.NUM.ENT Números enteros en contexto | — | sin plantillas aprobadas | — | — |
| MAT.DIV.MCD Máximo común divisor | 2 | 1, 3, 4, 5 | p2: 2.0 | sí |
| MAT.DIV.REGLAS Criterios de divisibilidad | — | sin plantillas aprobadas | — | — |
| MAT.DIV.MULDIV Múltiplos y divisores | — | sin plantillas aprobadas | — | — |
| MAT.DIV.PRIMOS Primos, compuestos y factorización | — | sin plantillas aprobadas | — | — |
| MAT.DIV.MCM Mínimo común múltiplo | — | sin plantillas aprobadas | — | — |
| MAT.OPE.ECUAC Ecuaciones de primer grado | 2, 3, 4 | 1, 5 | p2: 2.0 · p3: 0.0 · p4: 0.0 | sí |
| MAT.OPE.JER Jerarquía de las operaciones | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.OPE.COMB Operaciones combinadas con paréntesis y corchetes | 3, 4 | 1, 2, 5 | p3: 0.0 · p4: 0.0 | sí |
| MAT.OPE.POT Potencias | — | sin plantillas aprobadas | — | — |
| MAT.OPE.RAIZ Raíz cuadrada exacta | — | sin plantillas aprobadas | — | — |
| MAT.OPE.MENTAL Cálculo mental y estimación | — | sin plantillas aprobadas | — | — |
| MAT.OPE.INCOG Término desconocido | 3 | 1, 2, 4, 5 | p3: 0.0 | sí |
| MAT.ROM.LEER Leer números romanos | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.ROM.ESCR Escribir números romanos | 2, 3 | 1, 4, 5 | p2: 2.0 · p3: 0.0 | sí |
| MAT.EST.CENTRAL Media, mediana, moda y rango | 1, 2, 3, 4, 5 | — | p1: 2.0 · p2: 1.67 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| MAT.EST.FREC Frecuencias absolutas y relativas | 1, 2, 3, 4, 5 | — | p1: 2.0 · p2: 2.0 · p3: 0.0 · p4: 0.0 · p5: 0.0 | sí |
| MAT.EST.GRAF Gráficos estadísticos | — | sin plantillas aprobadas | — | — |
| MAT.EST.POBL Muestra y población | — | sin plantillas aprobadas | — | — |
| MAT.PRO.LAPLACE Probabilidad de un suceso | 2 | 1, 3, 4, 5 | p2: 2.0 | sí |
| MAT.PRO.SUCESOS Tipos de sucesos | 1, 2, 3, 4 | 5 | p1: 2.0 · p2: 2.0 · p3: 0.0 · p4: 0.0 | sí |
| MAT.PRO.RECUENTO Diagramas de árbol y recuento | — | sin plantillas aprobadas | — | — |
| MAT.ALG.PATR Patrones y series | — | sin plantillas aprobadas | — | — |
| MAT.ALG.IGUAL Igualdades y desigualdades | — | sin plantillas aprobadas | — | — |
| MAT.ALG.ALGO Algoritmos sencillos | — | sin plantillas aprobadas | — | — |

9 de 65 competencias con plantillas tienen los 5 peldaños (Descubrir, Practicar, Resolver, Transferir y Dominar) solo con plantillas.

Contrato de intento (E6) en el código: `FlujoIntento` (primer intento → pista y reintento → solución) y `RetencionJuegos` (variante sin ayudas a los 2 días) en `Educulter/Core/Juegos/ContratoIntento.swift`. Por ítem se comprueba que los peldaños 1–2 tienen pista o mensaje para el reintento (columna E6 de la tabla).

### Nivel 4 frente al examen (C3)

| Competencia | Preguntas oficiales | Mecánicas del nivel 4 | Diferencias claras |
|---|---|---|---|
| LEN.CLA.SUSTADJ | 4 | clasificar | — |
| LEN.COM.RESU | 7 | recuerdo | — |
| LEN.LEX.CAMPO | 1 | clasificar | — |
| LEN.LEX.DICC | 1 | eleccion, ordenar | — |
| LEN.LEX.POLI | 1 | eleccion, emparejar | el examen pide producir la respuesta por escrito; el nivel 4 solo pide reconocer (eleccion, emparejar) |
| LEN.ORT.AGU | 1 | clasificar, colocarTilde, marcarTexto | — |
| LEN.ORT.DIA | 2 | editor, eleccion | — |
| LEN.ORT.HOM | 1 | editor, eleccion | — |
| LEN.SIN.COMPL | 6 | clasificar, eleccion, rayosX | — |
| LEN.SIN.SUJPRED | 1 | eleccion, rayosX | — |
| LEN.VER.ANALISIS | 5 | ruedas | — |
| MAT.DIV.MCD | 1 | numerico | — |
| MAT.EST.CENTRAL | 5 | eleccion, numerico | — |
| MAT.NUM.ORDEN | 6 | ordenar | — |
| MAT.OPE.INCOG | 4 | numerico | el examen lleva decimales y el nivel 4 nunca |
| MAT.PRO.LAPLACE | 3 | numerico | el examen lleva fracciones y el nivel 4 nunca |

## Tabla por plantilla

Columnas: semáforo global y color de cada criterio (A1 una correcta, A2 enunciado, A3 distractores con error, B1 duplicados, B2 diversidad o cobertura, B3 misma respuesta, B4 posición, B5 banco en la ronda, C2 pistas superficiales, D dificultad, E2 ejemplo, E3 pistas, E5 mensajes con error, E6 reintento, F1 tiempo, F3 mensajes). «·» = no aplica.

| Plantilla | Estado | Tipo · mecánica | Sem. | A1 | A2 | A3 | B1 | B2 | B3 | B4 | B5 | C2 | D | E2 | E3 | E5 | E6 | F1 | F3 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| LEN.COM.RESU.G01 | apro | evidenciaResumen · recuerdo | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟡 | · | · | · | 🔴 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.COM.TEMA.G01 | apro | evidenciaResumen · evidencia | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | · | · | · | 🔴 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.COM.TEMA.G02 | apro | evidenciaResumen · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | · | 🟡 | 🔴 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.COM.TEMA.G03 | apro | evidenciaResumen · recuerdo | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟡 | · | · | · | 🔴 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.FOR.COMP.G01 | apro | formacion · construir | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.FOR.DER.G01 | apro | formacion · construir | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.FOR.ESTR.G03 | apro | glosario · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | · | · | · | 🟢 | 🟡 | · | 🟢 | 🟡 | 🟢 | 🟢 |
| LEN.LEX.CAMPO.G01 | apro | formacion · clasificar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LEX.DICC.G01 | apro | ordenAlfabetico · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.HIST.G01 | apro | literatura · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.HIST.G04 | apro | literatura · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🔴 | 🟢 | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LIT.INF.G02 | apro | literatura · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LIT.UNIV.G02 | apro | literatura · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.AGU.G01 | apro | colocarTilde · colocarTilde | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.AGU.G02 | apro | colocarTilde · colocarTilde | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.AGU.G03 | apro | clasificarAcentuacion · clasificar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.AGU.G04 | apro | silabaTonica · marcarTexto | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | 🟡 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.CTX.G01 | apro | tildeContexto · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.DIA.G01 | apro | fraseHueco · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🟢 | · | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.DIA.G02 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.DIA.G03 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.DIA.G04 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.HOM.G01 | apro | fraseHueco · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.HOM.G02 | apro | fraseHueco · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.HOM.G03 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.HOM.G04 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.HOM.G05 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🔴 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.PQ.G01 | apro | fraseHueco · construir | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | · | · | · | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.PQ.G02 | apro | editor · editor | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | · | 🔴 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.CLASE.G01 | apro | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.CLASE.G02 | apro | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.CLASE.G03 | apro | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.COMPL.G02 | borr | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🔴 | 🟢 | 🔴 | 🟢 | 🟡 | · | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.COMPL.G03 | apro | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🔴 | 🟢 | 🟡 | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.COMPL.G05 | apro | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🔴 | 🟢 | 🔴 | 🟢 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.COMPL.G06 | apro | oracionSimple · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🔴 | 🟢 | 🔴 | 🟢 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.VER.ANALISIS.G01 | borr | analisisVerbal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟡 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.VER.ANALISIS.G02 | apro | analisisVerbal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟡 | · | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.VER.ANALISIS.G03 | apro | analisisVerbal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.VER.ANALISIS.G04 | apro | analisisVerbal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.VER.ANALISIS.G05 | apro | analisisVerbal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.VER.ANALISIS.G06 | apro | analisisVerbal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟡 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.DIV.MCD.G01 | apro | mcmMcd · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🔴 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G01 | apro | estadisticaBasica · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🟢 | · | 🟢 | · | · | 🟢 | 🟡 | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G02 | apro | medidasCentrales · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G03 | apro | medidasCentrales · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G04 | apro | medidasCentrales · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G05 | apro | medidasCentrales · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🔴 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G06 | apro | medidasCentrales · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G07 | apro | medidasCentrales · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.CENTRAL.G08 | apro | medidasCentrales · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🔴 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.FREC.G01 | apro | frecuencias · frecuencias | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.EST.FREC.G02 | apro | frecuencias · frecuencias | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.EST.FREC.G03 | apro | frecuencias · frecuencias | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.FREC.G04 | apro | frecuencias · frecuencias | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.FREC.G05 | apro | frecuencias · frecuencias | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.EST.FREC.G06 | apro | frecuencias · frecuencias | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.AREA.G01 | apro | areaCompuesta · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.GEO.AREA.G02 | apro | areaCompuesta · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.GEO.AREA.G03 | apro | areaCompuesta · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.AREA.G04 | apro | areaCompuesta · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.AREA.G05 | apro | areaCompuesta · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.AREA.G06 | apro | areaCompuesta · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.VOL.G01 | apro | volumen · figuraVolumen | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.GEO.VOL.G02 | apro | volumen · figuraVolumen | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.GEO.VOL.G03 | apro | volumen · figuraVolumen | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.VOL.G04 | apro | volumen · figuraVolumen | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.VOL.G05 | apro | volumen · figuraVolumen | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.GEO.VOL.G06 | apro | volumen · figuraVolumen | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.NUM.FRAOP.G01 | apro | fraccionesOperar · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.NUM.FRAOP.G02 | apro | fraccionesOperar · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.NUM.FRAOP.G03 | apro | fraccionesOperar · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.NUM.FRAPROB.G01 | apro | problemaFraccion · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.NUM.FRAPROB.G02 | apro | problemaFraccion · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.NUM.FRAREP.G01 | borr | fraccionBarras · fraccionBarras | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🔴 | · | 🟢 | · | 🟡 | · | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 |
| MAT.NUM.ORDEN.G01 | apro | ordenarNumeros · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.NUM.ORDEN.G02 | apro | ordenarNumeros · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.OPE.COMB.G01 | apro | operacionesCombinadas · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟡 | 🟢 |
| MAT.OPE.COMB.G02 | apro | operacionesCombinadas · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟡 | 🟢 |
| MAT.OPE.ECUAC.G01 | apro | ecuacionLineal · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.OPE.ECUAC.G02 | apro | ecuacionLineal · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.OPE.ECUAC.G03 | apro | ecuacionLineal · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.OPE.INCOG.G02 | apro | terminoDesconocido · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.OPE.JER.G01 | apro | operacionesCombinadas · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.OPE.JER.G02 | apro | operacionesCombinadas · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟡 | 🟢 |
| MAT.POR.CALC.G01 | apro | porcentajeDe · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.POR.CALC.G02 | apro | porcentajeDe · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.POR.PROP.G01 | apro | reglaDeTres · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.POR.PROP.G02 | apro | reglaDeTres · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.POR.TOTAL.G01 | apro | porcentajeDe · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.POR.VAR.G01 | apro | porcentajeDe · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.POR.VAR.G02 | apro | porcentajeDe · construir | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.PRO.LAPLACE.G01 | apro | probabilidadSimple · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🔴 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.PRO.SUCESOS.G01 | apro | sucesos · marcarTexto | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🔴 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.PRO.SUCESOS.G03 | apro | sucesos · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | 🔴 | 🟡 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.PRO.SUCESOS.G04 | apro | sucesos · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | 🟢 | 🔴 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.ESC.G01 | apro | escala · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.ESC.G02 | apro | escala · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟡 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.LMC.G01 | apro | conversionUnidades · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.UNI.LMC.G02 | apro | conversionUnidades · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.SUP.G01 | apro | conversionUnidades · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.TIEM.G01 | apro | sexagesimal · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.UNI.TIEM.G02 | apro | sexagesimal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.TIEM.G03 | apro | sexagesimal · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.UNI.VOL.G01 | apro | conversionUnidades · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.CLA.JUST.G01 | apro | glosario · emparejar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | 🟡 | · | 🟢 | 🟡 | 🟢 | 🟢 |
| LEN.CLA.JUST.G02 | apro | glosario · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | · | 🟢 | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.CLA.JUST.G03 | apro | glosario · recuerdo | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | · | · | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.CLA.SUSTADJ.G01 | borr | oracionSimple · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.FOR.CLAS.G01 | apro | formacion · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.FOR.CLAS.G02 | apro | formacion · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LEX.DICC.G02 | apro | lema · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LEX.POLI.G01 | apro | glosario · emparejar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | 🟡 | · | 🟢 | 🟡 | 🟢 | 🟢 |
| LEN.LEX.POLI.G02 | apro | glosario · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | · | 🟢 | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.GEN.G01 | apro | literatura · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.ORT.HIA.G01 | apro | glosario · emparejar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | · | · | · | 🟢 | 🟡 | · | 🟢 | 🟡 | 🟢 | 🟢 |
| LEN.REC.DEF.G01 | apro | recursos · emparejar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | 🟡 | · | 🟢 | 🟡 | 🟢 | 🟢 |
| LEN.SIN.COMPL.G01 | borr | oracionSimple · rayosX | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.COMPL.G04 | apro | oracionSimple · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.COMPL.G07 | apro | oracionSimple · rayosX | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.SUJPRED.G01 | apro | oracionSimple · rayosX | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.SUJPRED.G02 | apro | oracionSimple · rayosX | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.SIN.SUJPRED.G03 | apro | oracionSimple · rayosX | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.SUJPRED.G04 | apro | oracionSimple · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.SIN.SUJPRED.G05 | apro | oracionSimple · rayosX | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.VER.NOPERS.G01 | apro | formasNoPersonales · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.VER.NOPERS.G02 | apro | formasNoPersonales · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.VER.NOPERS.G03 | apro | formasNoPersonales · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.VER.NOPERS.G04 | apro | formasNoPersonales · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.VER.NOPERS.G05 | apro | formasNoPersonales · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.PRO.SUCESOS.G02 | apro | sucesos · clasificar | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | · | 🟢 | · | 🟡 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.ROM.ESCR.G01 | apro | romanos · construir | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.ROM.ESCR.G02 | apro | romanos · construir | 🟡 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| MAT.ROM.LEER.G01 | apro | romanos · numerico | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | · | 🟢 | · | 🟢 | · | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 |
| MAT.ROM.LEER.G02 | apro | romanos · eleccion | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.CLA.VAR.G01 | apro | palabrasVariables · clasificar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.CLA.VAR.G02 | apro | palabrasVariables · clasificar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.FOR.ESTR.G01 | apro | formacion · segmentar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.FOR.ESTR.G02 | apro | glosario · eleccion | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.GEN.G02 | apro | literatura · clasificar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LIT.GEN.G03 | apro | literatura · clasificar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LIT.HIST.G02 | apro | literatura · emparejar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.HIST.G03 | apro | literatura · ordenar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.HIST.G05 | apro | literatura · ordenar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LIT.INF.G01 | apro | literatura · emparejar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.INF.G03 | apro | literatura · ordenar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.LIT.UNIV.G01 | apro | literatura · emparejar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.LIT.UNIV.G03 | apro | literatura · ordenar | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.ORT.HIA.G02 | apro | glosario · eleccion | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | 🟢 | · | · | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.REC.DEF.G02 | apro | recursos · recuerdo | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| LEN.REC.FIG.G01 | apro | recursos · eleccion | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| LEN.REC.FIG.G02 | apro | recursos · marcarTexto | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🟢 | · | 🟢 | · | · | 🟢 | · | 🟢 | 🟢 |
| estático:LEN.CLA.SUSTADJ | borr | estatico · clasificar | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 |
| estático:LEN.CLA.VERBO | borr | estatico · marcarTexto | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🔴 | 🟢 | 🟢 | 🟢 |
| estático:LEN.COM.GEN | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.COM.INFER | apro | estatico · verdaderoFalso | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟡 |
| estático:LEN.COM.PROP | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | · | 🟢 | 🟢 |
| estático:LEN.COM.RESU | apro | estatico · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.COM.SITU | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:LEN.COM.TEMA | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 |
| estático:LEN.COM.TIPO | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.LEX.CAMPO | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟡 |
| estático:LEN.LEX.CTX | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟡 | 🟢 | 🟢 | 🟡 |
| estático:LEN.LEX.DEN | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟡 | · | 🟢 | 🟡 |
| estático:LEN.LEX.DICC | apro | estatico · ordenar | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟡 |
| estático:LEN.LEX.FRAS | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.LEX.POLI | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 |
| estático:LEN.LEX.REG | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.LEX.SIN | apro | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟡 |
| estático:LEN.LEX.SINON | borr | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.LIT.AUTOBRA | borr | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | 🟡 | 🟢 | 🟢 |
| estático:LEN.LIT.CRONO | borr | estatico · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:LEN.ORT.AGU | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🟡 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟡 |
| estático:LEN.ORT.DIA | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:LEN.ORT.HIA | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:LEN.ORT.HOM | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 |
| estático:LEN.ORT.PQ | apro | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟡 |
| estático:LEN.REC.FIGURAS | borr | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🔴 | 🟢 | 🟢 | 🟡 |
| estático:LEN.SIN.COMPL | borr | estatico · rayosX | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🔴 | · | 🟢 | 🟢 |
| estático:LEN.SIN.SUJPRED | borr | estatico · rayosX | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🔴 | 🟢 | 🟢 | 🟢 |
| estático:LEN.VER.ANALISIS | borr | estatico · ruedas | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:MAT.DIV.MCD | borr | estatico · construir | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🟢 | · | 🟢 | 🟢 |
| estático:MAT.GEO.AREA | borr | estatico · figuraArea | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | · | 🟢 | · | 🟢 | 🟢 |
| estático:MAT.GEO.TRIANG | borr | estatico · verdaderoFalso | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | · | 🔴 | 🟢 | 🟢 | 🟢 |
| estático:MAT.NUM.FRAEQ | apro | estatico · fraccionBarras | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:MAT.NUM.FRAREP | apro | estatico · fraccionBarras | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:MAT.OPE.EQUIV | borr | estatico · verdaderoFalso | 🔴 | 🟢 | 🟢 | 🟢 | 🟡 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟢 | 🟢 | 🟢 |
| estático:MAT.OPE.FRACSUM | borr | estatico · numerico | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🔴 | · | 🟢 | 🟢 |
| estático:MAT.OPE.JERARQ | borr | estatico · ordenar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🔴 | 🟢 | 🟡 | 🟢 |
| estático:MAT.POR.PORCENT | borr | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | · | 🔴 | · | 🟢 | 🟡 |
| estático:MAT.ROM.LECTURA | borr | estatico · eleccion | 🔴 | 🟢 | 🟢 | 🔴 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🔴 | 🟢 | 🟢 | 🟡 |
| estático:MAT.UNI.LONG | borr | estatico · emparejar | 🔴 | 🟢 | 🟢 | 🟢 | 🟢 | · | 🔴 | · | · | · | · | · | 🟢 | 🟢 | 🟡 | 🟢 | 🟢 |

## Detalle de cada plantilla con problemas

Un ejemplo real del volcado para cada criterio en ámbar o rojo.

### 🔴 LEN.COM.RESU.G01 · LEN.COM.RESU · evidenciaResumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 98%, n2 98%, n3 98%, n4 98%, n5 98%, n6 98%; 5 ítems idénticos en otra plantilla (LEN.COM.TEMA.G03)  
  Ejemplo: ids: `LEN.COM.RESU.G01@d6#195`, `LEN.COM.TEMA.G03@d6#195`
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «Las abejas viven en colmenas organizadas y, además de produc» es la correcta en el 20% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.RESU.G01@d1#0` «Resume «Las abejas» en una o dos frases con tus palabras.» → **Las abejas viven en colmenas organizadas y, además de producir miel, polinizan las plantas, por lo que su desaparición amenazaría muchos de nuestros alimentos.**
- 🔴 **D Progresión de dificultad 1→6:** complejidad del generador (banco fijo): sin subida real del nivel 1 al 6 (la otra medida tampoco sube)  
  Ejemplo: `LEN.COM.RESU.G01@d6#0` «Resume «Las abejas» en una o dos frases con tus palabras.» → **Las abejas viven en colmenas organizadas y, además de producir miel, polinizan las plantas, por lo que su desaparición amenazaría muchos de nuestros alimentos.**

### 🔴 LEN.COM.TEMA.G01 · LEN.COM.TEMA · evidenciaResumen (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «al pasar de flor en flor transportan el polen y permiten que» es la correcta en el 20% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.TEMA.G01@d1#0` «Toca la frase que expresa la idea central de «Las abejas».» → **al pasar de flor en flor transportan el polen y permiten que muchas plantas den frutos. / Por eso, su desaparición pondría en peligro buena parte de los aliment** [Las abejas son insectos sociales que viven en colmenas organizadas. · En cada colmena hay una reina, que pone los huevos; · miles de obreras, que recogen néctar, fabrican la cera y cuidan de las crías; · y los zánganos, cuya función es fecundar a la reina. · Además de producir miel, las abejas cumplen una tarea esencial: · al pasar de flor en flor transportan el polen y permiten que muchas plantas den ]
- 🔴 **D Progresión de dificultad 1→6:** complejidad del generador (banco fijo): sin subida real del nivel 1 al 6 (la otra medida tampoco sube)  
  Ejemplo: `LEN.COM.TEMA.G01@d6#0` «Toca la frase que expresa la idea central de «Las abejas».» → **al pasar de flor en flor transportan el polen y permiten que muchas plantas den frutos. / Por eso, su desaparición pondría en peligro buena parte de los aliment** [Las abejas son insectos sociales que viven en colmenas organizadas. · En cada colmena hay una reina, que pone los huevos; · miles de obreras, que recogen néctar, fabrican la cera y cuidan de las crías; · y los zánganos, cuya función es fecundar a la reina. · Además de producir miel, las abejas cumplen una tarea esencial: · al pasar de flor en flor transportan el polen y permiten que muchas plantas den ]
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.COM.TEMA.G01@d1#0` «Toca la frase que expresa la idea central de «Las abejas».» → **al pasar de flor en flor transportan el polen y permiten que muchas plantas den frutos. / Por eso, su desaparición pondría en peligro buena parte de los aliment** [Las abejas son insectos sociales que viven en colmenas organizadas. · En cada colmena hay una reina, que pone los huevos; · miles de obreras, que recogen néctar, fabrican la cera y cuidan de las crías; · y los zánganos, cuya función es fecundar a la reina. · Además de producir miel, las abejas cumplen una tarea esencial: · al pasar de flor en flor transportan el polen y permiten que muchas plantas den ]

### 🔴 LEN.COM.TEMA.G02 · LEN.COM.TEMA · evidenciaResumen (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «La importancia de las abejas para las plantas y nuestra alim» es la correcta en el 20% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.TEMA.G02@d1#0` «¿Cuál es el tema de «Las abejas»?» → **La importancia de las abejas para las plantas y nuestra alimentación** [Los insectos · La función de la reina en la colmena · La importancia de las abejas para las plantas y nuestra alimentación]
- 🟡 **C2 Pistas superficiales en la elección:** la correcta es la opción más larga: 100%; solo la correcta comparte palabras con el enunciado: 60%  
  Ejemplo: `LEN.COM.TEMA.G02@d1#0` «¿Cuál es el tema de «Las abejas»?» → **La importancia de las abejas para las plantas y nuestra alimentación** [Los insectos · La función de la reina en la colmena · La importancia de las abejas para las plantas y nuestra alimentación]
- 🔴 **D Progresión de dificultad 1→6:** complejidad del generador (banco fijo): sin subida real del nivel 1 al 6 (la otra medida tampoco sube)  
  Ejemplo: `LEN.COM.TEMA.G02@d6#0` «¿Cuál es el tema de «Las abejas»?» → **La importancia de las abejas para las plantas y nuestra alimentación** [Los insectos · La importancia de las abejas para las plantas y nuestra alimentación · La función de la reina en la colmena]

### 🔴 LEN.COM.TEMA.G03 · LEN.COM.TEMA · evidenciaResumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 98%, n2 98%, n3 98%, n4 98%, n5 98%, n6 98%; 5 ítems idénticos en otra plantilla (LEN.COM.RESU.G01)  
  Ejemplo: ids: `LEN.COM.RESU.G01@d6#195`, `LEN.COM.TEMA.G03@d6#195`
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «Las abejas viven en colmenas organizadas y, además de produc» es la correcta en el 20% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.TEMA.G03@d1#0` «Resume «Las abejas» en una o dos frases con tus palabras.» → **Las abejas viven en colmenas organizadas y, además de producir miel, polinizan las plantas, por lo que su desaparición amenazaría muchos de nuestros alimentos.**
- 🔴 **D Progresión de dificultad 1→6:** complejidad del generador (banco fijo): sin subida real del nivel 1 al 6 (la otra medida tampoco sube)  
  Ejemplo: `LEN.COM.TEMA.G03@d6#0` «Resume «Las abejas» en una o dos frases con tus palabras.» → **Las abejas viven en colmenas organizadas y, además de producir miel, polinizan las plantas, por lo que su desaparición amenazaría muchos de nuestros alimentos.**

### 🔴 LEN.FOR.COMP.G01 · LEN.FOR.COMP · formacion (aprobado)

- 🔴 **B5 Banco repetido en una ronda de 10:** 120 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:aparato que amplifica el sonido en LEN.FOR.COMP.G01@d1#0, LEN.FOR.COMP.G01@d1#5)
- 🔴 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 229 de 1200 ítems (19%); una sola pista (no hay gradación posible)  
  Ejemplo: `LEN.FOR.COMP.G01@d1#1` «Forma con las piezas la palabra que significa «entrada de una calle».» → **boca + calle** [des- · calle · -mente · boca] — pistas: «Piensa primero en la palabra de la que viene: «boca + calle».»

### 🔴 LEN.FOR.DER.G01 · LEN.FOR.DER · formacion (aprobado)

- 🔴 **B5 Banco repetido en una ronda de 10:** 104 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:quitar lo que estaba hecho en LEN.FOR.DER.G01@d1#2, LEN.FOR.DER.G01@d1#5)

### 🔴 LEN.FOR.ESTR.G03 · LEN.FOR.ESTR · glosario (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «familia léxica → conjunto de palabras que comparten el mismo» es la correcta en el 100% de los ítems (límite 25%)  
  Ejemplo: `LEN.FOR.ESTR.G03@d1#0` «Une cada término con su definición.» → **familia léxica → conjunto de palabras que comparten el mismo lexema \| lexema → parte de la palabra que aporta el significado principal \| morfema → parte de la p** [lexema · familia léxica · morfema · parte de la palabra que aporta el significado principal · conjunto de palabras que comparten el mismo lexema · parte de la palabra que aporta información gramatical o forma palabras nuevas]
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.FOR.ESTR.G03@d1#0` «Une cada término con su definición.» → **familia léxica → conjunto de palabras que comparten el mismo lexema \| lexema → parte de la palabra que aporta el significado principal \| morfema → parte de la p** [lexema · familia léxica · morfema · parte de la palabra que aporta el significado principal · conjunto de palabras que comparten el mismo lexema · parte de la palabra que aporta información gramatical o forma palabras nuevas]
- 🟡 **E6 Contrato de intento:** 1200 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.FOR.ESTR.G03@d1#0` «Une cada término con su definición.» → **familia léxica → conjunto de palabras que comparten el mismo lexema \| lexema → parte de la palabra que aporta el significado principal \| morfema → parte de la p** [lexema · familia léxica · morfema · parte de la palabra que aporta el significado principal · conjunto de palabras que comparten el mismo lexema · parte de la palabra que aporta información gramatical o forma palabras nuevas]

### 🔴 LEN.LEX.CAMPO.G01 · LEN.LEX.CAMPO · formacion (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «lechero → De la familia de «leche» | lechería → De la famili» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `LEN.LEX.CAMPO.G01@d1#15` «¿Qué palabras son de la familia léxica de «leche»?» → **lechero → De la familia de «leche» \| lechería → De la familia de «leche» \| lecho → No es de la familia \| lechoso → De la familia de «leche»** [lecho · lechoso · lechería · lechero]
- 🔴 **B5 Banco repetido en una ronda de 10:** 114 de 114 rondas de 10 repiten una entrada de banco (p. ej. cita:flor en LEN.LEX.CAMPO.G01@d1#0, LEN.LEX.CAMPO.G01@d1#12)

### 🔴 LEN.LEX.DICC.G01 · LEN.LEX.DICC · ordenAlfabetico (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Ordena estas P como aparecerían en el diccionario. ‖ ordenar ‖ P · P · P · P»)  
  Ejemplo: `LEN.LEX.DICC.G01@d1#0` «Ordena estas palabras como aparecerían en el diccionario.» → **anís < anterior < está < función** [está · anterior · anís · función]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.LEX.DICC.G01@d6#0` «Ordena estas palabras como aparecerían en el diccionario.» → **cuéntamelo < cuento < cuidado < unión** [unión · cuento · cuéntamelo · cuidado]
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.LEX.DICC.G01@d1#0` «Ordena estas palabras como aparecerían en el diccionario.» → **anís < anterior < está < función** [está · anterior · anís · función]

### 🔴 LEN.LIT.HIST.G01 · LEN.LIT.HIST · literatura (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Siglo XX» es la correcta en el 64% de los ítems (límite 15%)  
  Ejemplo: `LEN.LIT.HIST.G01@d2#1` «¿De qué siglo es «Los intereses creados», de Jacinto Benavente?» → **Siglo XX** [Siglo XVII · Siglo XX · Siglo XVIII]
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.LIT.HIST.G01@d1#0` «¿De qué siglo es «Entremeses», de Miguel de Cervantes?» → **Siglo XVII** [Siglo XV · Siglo XX · Siglo XIV · Siglo XVII]
- 🔴 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 146 de 1200 ítems (12%); una sola pista (no hay gradación posible)  
  Ejemplo: `LEN.LIT.HIST.G01@d1#0` «¿De qué siglo es «Entremeses», de Miguel de Cervantes?» → **Siglo XVII** [Siglo XV · Siglo XX · Siglo XIV · Siglo XVII] — pistas: «El siglo XVII va de 1601 a 1700: suma uno a las centenas del año.»

### 🔴 LEN.LIT.HIST.G04 · LEN.LIT.HIST · literatura (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «Literatura de posguerra» es la correcta en el 24% de los ítems (límite 15%)  
  Ejemplo: `LEN.LIT.HIST.G04@d1#2` «¿A qué movimiento o época pertenece «Historia de una escalera», de Antonio Buero Vallejo?» → **Literatura de posguerra** [Realismo y Naturalismo · Posromanticismo · Prerrenacimiento · Literatura de posguerra]
- 🔴 **B5 Banco repetido en una ronda de 10:** 38 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:fabulas morales en LEN.LIT.HIST.G04@d1#12, LEN.LIT.HIST.G04@d1#18)

### 🔴 LEN.LIT.INF.G02 · LEN.LIT.INF · literatura (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Siglo XX» es la correcta en el 57% de los ítems (límite 15%)  
  Ejemplo: `LEN.LIT.INF.G02@d2#1` «¿De qué siglo es «Matilda», de Roald Dahl?» → **Siglo XX** [Siglo XX · Siglo XVII · Siglo XVIII]

### 🔴 LEN.LIT.UNIV.G02 · LEN.LIT.UNIV · literatura (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 5: «Siglo XX» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.LIT.UNIV.G02@d5#1` «¿De qué siglo es «Cien años de soledad», de Gabriel García Márquez?» → **Siglo XX** [Siglo XIX · Siglo XX · Siglo XVIII · Siglo XXI]

### 🔴 LEN.ORT.AGU.G01 · LEN.ORT.AGU · colocarTilde (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 29%, n2 27%, n3 70%, n4 72%, n5 96%, n6 80%; 304 ítems idénticos en otra plantilla (LEN.ORT.AGU.G02, LEN.ORT.AGU.G02, estático:LEN.ORT.AGU, estático:LEN.ORT.AGU)  
  Ejemplo: ids: `LEN.ORT.AGU.G01@d1#57`, `LEN.ORT.AGU.G02@d1#96`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «¿P va la P? P P lleva, pulsa «P P». ‖ colocarTilde ‖ »)  
  Ejemplo: `LEN.ORT.AGU.G01@d1#0` «¿Dónde va la tilde? Si no lleva, pulsa «Sin tilde».» → **mujer**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (3.02) al 5 (2.59) (la otra medida sí sube)  
  Ejemplo: `LEN.ORT.AGU.G01@d5#0` «¿Dónde va la tilde? Si no lleva, pulsa «Sin tilde».» → **tictacs**

### 🔴 LEN.ORT.AGU.G02 · LEN.ORT.AGU · colocarTilde (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 26%, n2 29%, n3 70%, n4 72%, n5 96%, n6 80%; 301 ítems idénticos en otra plantilla (LEN.ORT.AGU.G01, LEN.ORT.AGU.G01, estático:LEN.ORT.AGU, estático:LEN.ORT.AGU)  
  Ejemplo: ids: `LEN.ORT.AGU.G01@d1#57`, `LEN.ORT.AGU.G02@d1#96`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «¿P va la P? P P lleva, pulsa «P P». ‖ colocarTilde ‖ »)  
  Ejemplo: `LEN.ORT.AGU.G02@d1#0` «¿Dónde va la tilde? Si no lleva, pulsa «Sin tilde».» → **farol**
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «bíceps» es la correcta en el 18% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.AGU.G02@d5#13` «¿Dónde va la tilde? Si no lleva, pulsa «Sin tilde».» → **bíceps**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (3.01) al 5 (2.57) (la otra medida sí sube)  
  Ejemplo: `LEN.ORT.AGU.G02@d5#0` «¿Dónde va la tilde? Si no lleva, pulsa «Sin tilde».» → **cómics**

### 🔴 LEN.ORT.AGU.G03 · LEN.ORT.AGU · clasificarAcentuacion (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 79 veces: «Clasifica P P según P P tónica. ‖ clasificar ‖ P · P · P · P · P»)  
  Ejemplo: `LEN.ORT.AGU.G03@d1#1` «Clasifica cada palabra según su sílaba tónica.» → **crimen → Llana \| cárcel → Llana \| peor → Aguda \| suma → Llana \| ámbar → Llana** [peor · cárcel · crimen · ámbar · suma]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (1.90) al 6 (1.83); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.ORT.AGU.G03@d6#0` «Clasifica cada palabra según su sílaba tónica.» → **diría → Llana \| japoneses → Llana \| saber → Aguda \| sitúa → Llana** [diría · sitúa · saber · japoneses]

### 🔴 LEN.ORT.AGU.G04 · LEN.ORT.AGU · silabaTonica (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 5: 0.02 (4 esqueletos en 200 ítems; el más repetido sale 61 veces: «Marca la P tónica de «P». ‖ marcarTexto ‖ tacs · tic»)  
  Ejemplo: `LEN.ORT.AGU.G04@d5#1` «Marca la sílaba tónica de «tictacs».» → **tacs** [tic · tacs]
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «tacs» es la correcta en el 30% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.AGU.G04@d5#1` «Marca la sílaba tónica de «tictacs».» → **tacs** [tic · tacs]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (1.31) al 5 (1.03) (la otra medida sí sube)  
  Ejemplo: `LEN.ORT.AGU.G04@d5#0` «Marca la sílaba tónica de «zigzags».» → **zags** [zig · zags]
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.ORT.AGU.G04@d1#0` «Marca la sílaba tónica de «pedir».» → **dir** [pe · dir]
- 🟡 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 3 de 1200 ítems (0%); una sola pista (no hay gradación posible)  
  Ejemplo: `LEN.ORT.AGU.G04@d1#41` «Marca la sílaba tónica de «jamás».» → **más** [ja · más] — pistas: «Pronuncia la palabra y escucha qué sílaba suena más fuerte.»

### 🔴 LEN.ORT.CTX.G01 · LEN.ORT.CTX · tildeContexto (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 6: «frio» es la correcta en el 57% de los ítems (límite 38%)  
  Ejemplo: `LEN.ORT.CTX.G01@d6#0` «Elige la forma correcta: Mi padre _____ un huevo para cenar.» → **frio** [frío · frio]

### 🔴 LEN.ORT.DIA.G01 · LEN.ORT.DIA · fraseHueco (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 6: «mas» es la correcta en el 100% de los ítems (límite 75%)  
  Ejemplo: `LEN.ORT.DIA.G01@d6#0` «Elige la forma correcta: Lo intentó, _____ no lo consiguió.» → **mas** [más · mas]

### 🔴 LEN.ORT.DIA.G02 · LEN.ORT.DIA · editor (aprobado)

- 🔴 **B5 Banco repetido en una ronda de 10:** 36 de 118 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0026 en LEN.ORT.DIA.G02@d4#0, LEN.ORT.DIA.G02@d4#6)

### 🔴 LEN.ORT.DIA.G03 · LEN.ORT.DIA · editor (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 91%, n2 82%, n3 76%, n4 2%, n5 0%, n6 0%; 64 ítems idénticos en otra plantilla (LEN.ORT.DIA.G04)  
  Ejemplo: ids: `LEN.ORT.DIA.G03@d3#63`, `LEN.ORT.DIA.G04@d3#180`
- 🔴 **B5 Banco repetido en una ronda de 10:** 42 de 117 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0050 en LEN.ORT.DIA.G03@d4#5, LEN.ORT.DIA.G03@d4#9)

### 🔴 LEN.ORT.DIA.G04 · LEN.ORT.DIA · editor (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 91%, n2 82%, n3 76%, n4 2%, n5 0%, n6 0%; 64 ítems idénticos en otra plantilla (LEN.ORT.DIA.G03)  
  Ejemplo: ids: `LEN.ORT.DIA.G03@d3#63`, `LEN.ORT.DIA.G04@d3#180`
- 🔴 **B5 Banco repetido en una ronda de 10:** 36 de 119 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0001 en LEN.ORT.DIA.G04@d4#12, LEN.ORT.DIA.G04@d4#16)

### 🔴 LEN.ORT.HOM.G01 · LEN.ORT.HOM · fraseHueco (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 96%, n2 95%, n3 93%, n4 98%, n5 99%, n6 99%; 39 ítems idénticos en otra plantilla (LEN.ORT.HOM.G02)  
  Ejemplo: ids: `LEN.ORT.HOM.G01@d1#187`, `LEN.ORT.HOM.G02@d1#197`
- 🔴 **B3 Respuesta correcta repetida:** nivel 5: «gravar» es la correcta en el 59% de los ítems (límite 38%)  
  Ejemplo: `LEN.ORT.HOM.G01@d5#0` «Elige la forma correcta: El Gobierno quiere _____ con un impuesto el tabaco.» → **gravar** [grabar · gravar]

### 🔴 LEN.ORT.HOM.G02 · LEN.ORT.HOM · fraseHueco (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 96%, n2 95%, n3 93%, n4 98%, n5 99%, n6 99%; 39 ítems idénticos en otra plantilla (LEN.ORT.HOM.G01)  
  Ejemplo: ids: `LEN.ORT.HOM.G01@d1#187`, `LEN.ORT.HOM.G02@d1#197`
- 🔴 **B3 Respuesta correcta repetida:** nivel 6: «haya» es la correcta en el 57% de los ítems (límite 38%)  
  Ejemplo: `LEN.ORT.HOM.G02@d6#3` «Elige la forma correcta: Un _____ es un árbol de hoja caduca.» → **haya** [haya · halla]

### 🔴 LEN.ORT.HOM.G03 · LEN.ORT.HOM · editor (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «ola» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.HOM.G03@d1#0` «Esta frase tiene una falta de ortografía. Encuéntrala y corrígela.» → **ola** [Una · hola · enorme · mojó · la · toalla.]
- 🔴 **B5 Banco repetido en una ronda de 10:** 78 de 116 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0064 en LEN.ORT.HOM.G03@d1#7, LEN.ORT.HOM.G03@d1#8)

### 🔴 LEN.ORT.HOM.G04 · LEN.ORT.HOM · editor (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 94%, n2 88%, n3 80%, n4 3%, n5 0%, n6 0%; 56 ítems idénticos en otra plantilla (LEN.ORT.HOM.G05)  
  Ejemplo: ids: `LEN.ORT.HOM.G04@d3#189`, `LEN.ORT.HOM.G05@d3#124`
- 🔴 **B5 Banco repetido en una ronda de 10:** 78 de 117 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0064 en LEN.ORT.HOM.G04@d1#2, LEN.ORT.HOM.G04@d1#9)

### 🔴 LEN.ORT.HOM.G05 · LEN.ORT.HOM · editor (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 94%, n2 88%, n3 80%, n4 3%, n5 0%, n6 0%; 56 ítems idénticos en otra plantilla (LEN.ORT.HOM.G04)  
  Ejemplo: ids: `LEN.ORT.HOM.G04@d3#189`, `LEN.ORT.HOM.G05@d3#124`
- 🔴 **B5 Banco repetido en una ronda de 10:** 80 de 117 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0065 en LEN.ORT.HOM.G05@d1#3, LEN.ORT.HOM.G05@d1#9)

### 🔴 LEN.ORT.PQ.G01 · LEN.ORT.PQ · fraseHueco (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «Dime por qué lloras.» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.ORT.PQ.G01@d3#0` «Completa con la forma correcta.» → **Dime por qué lloras.** [porqué · por qué · porque · por que]

### 🔴 LEN.ORT.PQ.G02 · LEN.ORT.PQ · editor (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «porque» es la correcta en el 52% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.PQ.G02@d2#3` «Esta frase tiene una falta de ortografía. Encuéntrala y corrígela.» → **porque** [No · vine · por que · estaba · enfermo.]
- 🔴 **B5 Banco repetido en una ronda de 10:** 98 de 98 rondas de 10 repiten una entrada de banco (p. ej. origen:FR.0057 en LEN.ORT.PQ.G02@d2#0, LEN.ORT.PQ.G02@d2#13)

### 🔴 LEN.SIN.CLASE.G01 · LEN.SIN.CLASE · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 6%, n2 2%, n3 3%, n4 1%, n5 0%, n6 0%; 127 ítems idénticos en otra plantilla (LEN.SIN.CLASE.G03, LEN.SIN.CLASE.G02, LEN.SIN.CLASE.G02, LEN.SIN.CLASE.G03)  
  Ejemplo: ids: `LEN.SIN.CLASE.G01@d1#1`, `LEN.SIN.CLASE.G03@d2#136`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 110 veces: «¿P P de P es «P P P»? ‖ eleccion ‖ Copulativa (atributiva) · Predicativa intransitiva · Predicativa transitiva»)  
  Ejemplo: `LEN.SIN.CLASE.G01@d1#0` «¿Qué clase de oración es «Los médicos descansan»?» → **Predicativa intransitiva** [Predicativa intransitiva · Predicativa transitiva · Copulativa (atributiva)]
- 🔴 **B3 Respuesta correcta repetida:** nivel 6: «Predicativa transitiva» es la correcta en el 70% de los ítems (límite 50%)  
  Ejemplo: `LEN.SIN.CLASE.G01@d6#3` «¿Qué clase de oración es «El cocinero prestará el coche a la niña tranquilamente»?» → **Predicativa transitiva** [Predicativa transitiva · Copulativa (atributiva) · Predicativa intransitiva]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (6.49) al 5 (6.27) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.CLASE.G01@d5#0` «¿Qué clase de oración es «El pueblo parece viejo»?» → **Copulativa (atributiva)** [Predicativa transitiva · Copulativa (atributiva) · Predicativa intransitiva]

### 🔴 LEN.SIN.CLASE.G02 · LEN.SIN.CLASE · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 4%, n2 2%, n3 2%, n4 0%, n5 0%, n6 0%; 133 ítems idénticos en otra plantilla (LEN.SIN.CLASE.G03, LEN.SIN.CLASE.G01, LEN.SIN.CLASE.G01, LEN.SIN.CLASE.G03)  
  Ejemplo: ids: `LEN.SIN.CLASE.G02@d1#13`, `LEN.SIN.CLASE.G03@d2#140`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 100 veces: «¿P P de P es «P P P»? ‖ eleccion ‖ Copulativa (atributiva) · Predicativa intransitiva · Predicativa transitiva»)  
  Ejemplo: `LEN.SIN.CLASE.G02@d1#2` «¿Qué clase de oración es «Las alumnas descansaban»?» → **Predicativa intransitiva** [Predicativa transitiva · Predicativa intransitiva · Copulativa (atributiva)]
- 🔴 **B3 Respuesta correcta repetida:** nivel 6: «Predicativa transitiva» es la correcta en el 67% de los ítems (límite 50%)  
  Ejemplo: `LEN.SIN.CLASE.G02@d6#0` «¿Qué clase de oración es «La alumna abrirá el cuaderno en verano»?» → **Predicativa transitiva** [Predicativa intransitiva · Copulativa (atributiva) · Predicativa transitiva]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (6.50) al 5 (6.22) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.CLASE.G02@d5#0` «¿Qué clase de oración es «A las cinco, los vecinos escribirán el mensaje precioso al cocinero»?» → **Predicativa transitiva** [Predicativa transitiva · Copulativa (atributiva) · Predicativa intransitiva]

### 🔴 LEN.SIN.CLASE.G03 · LEN.SIN.CLASE · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 6%, n2 3%, n3 2%, n4 0%, n5 0%, n6 0%; 141 ítems idénticos en otra plantilla (LEN.SIN.CLASE.G02, LEN.SIN.CLASE.G01, LEN.SIN.CLASE.G01, LEN.SIN.CLASE.G02)  
  Ejemplo: ids: `LEN.SIN.CLASE.G02@d1#13`, `LEN.SIN.CLASE.G03@d2#140`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 109 veces: «¿P P de P es «P P P»? ‖ eleccion ‖ Copulativa (atributiva) · Predicativa intransitiva · Predicativa transitiva»)  
  Ejemplo: `LEN.SIN.CLASE.G03@d1#0` «¿Qué clase de oración es «Las profesoras trabajan»?» → **Predicativa intransitiva** [Copulativa (atributiva) · Predicativa intransitiva · Predicativa transitiva]
- 🔴 **B3 Respuesta correcta repetida:** nivel 4: «Predicativa transitiva» es la correcta en el 66% de los ítems (límite 50%)  
  Ejemplo: `LEN.SIN.CLASE.G03@d4#1` «¿Qué clase de oración es «Los cocineros divertidos compraron la bicicleta al médico por la calle»?» → **Predicativa transitiva** [Predicativa transitiva · Copulativa (atributiva) · Predicativa intransitiva]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (6.49) al 5 (6.21) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.CLASE.G03@d5#0` «¿Qué clase de oración es «La niña trabajaba en la biblioteca»?» → **Predicativa intransitiva** [Predicativa intransitiva · Copulativa (atributiva) · Predicativa transitiva]

### 🔴 LEN.SIN.COMPL.G02 · LEN.SIN.COMPL · oracionSimple (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 1 ítems idénticos en otra plantilla (LEN.SIN.COMPL.G05)  
  Ejemplo: ids: `LEN.SIN.COMPL.G02@d2#11`, `LEN.SIN.COMPL.G05@d4#52`
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Sujeto» es la correcta en el 55% de los ítems (límite 15%)  
  Ejemplo: `LEN.SIN.COMPL.G02@d2#1` «¿Qué función cumple «La alumna» en «La alumna bailaba en casa»?» → **Sujeto** [Sujeto · CC de lugar · Complemento indirecto · CC de tiempo]
- 🔴 **B5 Banco repetido en una ronda de 10:** 50 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:el vecino en LEN.SIN.COMPL.G02@d1#1, LEN.SIN.COMPL.G02@d1#3)
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 3 (6.86) al 4 (6.64); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G02@d4#0` «¿Qué función cumple «en verano» en «Por la calle, corre el perro en verano»?» → **CC de tiempo** [CC de tiempo · CC de lugar · CC de modo · Complemento indirecto]
- 🔴 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 830 de 1200 ítems (69%); una sola pista (no hay gradación posible)  
  Ejemplo: `LEN.SIN.COMPL.G02@d1#1` «¿Qué función cumple «El vecino» en «El vecino parece simpático»?» → **Sujeto** [Complemento indirecto · CC de compañía · Sujeto · CC de lugar] — pistas: «El sujeto concuerda en número y persona con el verbo.»

### 🔴 LEN.SIN.COMPL.G03 · LEN.SIN.COMPL · oracionSimple (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «Sujeto» es la correcta en el 52% de los ítems (límite 15%)  
  Ejemplo: `LEN.SIN.COMPL.G03@d1#1` «¿Qué función cumple «El cocinero» en «El cocinero pinta la caja»?» → **Sujeto** [CC de modo · Complemento indirecto · CC de lugar · Sujeto]
- 🔴 **B5 Banco repetido en una ronda de 10:** 62 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:las profesoras en LEN.SIN.COMPL.G03@d1#31, LEN.SIN.COMPL.G03@d1#33)
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 3 (6.87) al 4 (6.66); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G03@d4#0` «¿Qué función cumple «a las alumnas» en «El vecino escribió el mensaje precioso a las alumnas en el colegio»?» → **Complemento indirecto** [Atributo · Complemento indirecto · CC de lugar · Complemento directo]
- 🔴 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 844 de 1200 ítems (70%); una sola pista (no hay gradación posible)  
  Ejemplo: `LEN.SIN.COMPL.G03@d1#1` «¿Qué función cumple «El cocinero» en «El cocinero pinta la caja»?» → **Sujeto** [CC de modo · Complemento indirecto · CC de lugar · Sujeto] — pistas: «El sujeto concuerda en número y persona con el verbo.»

### 🔴 LEN.SIN.COMPL.G05 · LEN.SIN.COMPL · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 1 ítems idénticos en otra plantilla (LEN.SIN.COMPL.G02)  
  Ejemplo: ids: `LEN.SIN.COMPL.G02@d2#11`, `LEN.SIN.COMPL.G05@d4#52`
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «Sujeto» es la correcta en el 54% de los ítems (límite 15%)  
  Ejemplo: `LEN.SIN.COMPL.G05@d1#0` «¿Qué función cumple «Las abuelas» en «Las abuelas trabajaban con su hermana»?» → **Sujeto** [Sujeto · CC de lugar · CC de tiempo · CC de compañía]
- 🔴 **B5 Banco repetido en una ronda de 10:** 64 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:las abuelas en LEN.SIN.COMPL.G05@d1#0, LEN.SIN.COMPL.G05@d1#3)
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 3 (6.90) al 4 (6.65); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G05@d4#0` «¿Qué función cumple «enfadado» en «El perro estuvo enfadado»?» → **Atributo** [Atributo · CC de modo · CC de compañía · CC de lugar]

### 🔴 LEN.SIN.COMPL.G06 · LEN.SIN.COMPL · oracionSimple (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.06 (11 esqueletos en 200 ítems; el más repetido sale 32 veces: «¿Por P P se sustituye «P P» en «P P P P P»? ‖ eleccion ‖ P · la · las · los»)  
  Ejemplo: `LEN.SIN.COMPL.G06@d1#0` «¿Por qué pronombre se sustituye «la mesa» en «Las alumnas dibujaron la mesa»?» → **la** [las · la · los · le]
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «lo» es la correcta en el 41% de los ítems (límite 25%)  
  Ejemplo: `LEN.SIN.COMPL.G06@d1#5` «¿Por qué pronombre se sustituye «el libro» en «El médico miraba el libro»?» → **lo** [la · les · le · lo]
- 🔴 **B5 Banco repetido en una ronda de 10:** 77 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:el libro en LEN.SIN.COMPL.G06@d1#5, LEN.SIN.COMPL.G06@d1#6)
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.05) al 5 (6.79); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G06@d5#0` «¿Por qué pronombre se sustituye «a su vecino» en «Los niños divertidos regalaban la caja azul a su vecino tranquilamente»?» → **le** [las · le · lo · los]

### 🔴 LEN.VER.ANALISIS.G01 · LEN.VER.ANALISIS · analisisVerbal (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 29%, n2 16%, n3 11%, n4 6%, n5 4%, n6 4%; 396 ítems idénticos en otra plantilla (LEN.VER.ANALISIS.G02, LEN.VER.ANALISIS.G03, LEN.VER.ANALISIS.G02, LEN.VER.ANALISIS.G03)  
  Ejemplo: ids: `LEN.VER.ANALISIS.G01@d1#161`, `LEN.VER.ANALISIS.G02@d1#110`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Analiza la forma verbal «P» (P P). ‖ ruedas ‖ Futuro P · N.ª · N.ª · N.ª · P · P · P P P · Plural · Singular · Subjuntiv»)  
  Ejemplo: `LEN.VER.ANALISIS.G01@d1#0` «Analiza la forma verbal «dibujáis» (verbo dibujar).» → **Persona: 2.ª \| Número: Plural \| Tiempo: Presente \| Modo: Indicativo** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]
- 🟡 **B5 Banco repetido en una ronda de 10:** 1 de 119 rondas de 10 repiten una entrada de banco (p. ej. cita:camino en LEN.VER.ANALISIS.G01@d6#143, LEN.VER.ANALISIS.G01@d6#146)

### 🔴 LEN.VER.ANALISIS.G02 · LEN.VER.ANALISIS · analisisVerbal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 30%, n2 14%, n3 9%, n4 6%, n5 3%, n6 3%; 415 ítems idénticos en otra plantilla (LEN.VER.ANALISIS.G03, LEN.VER.ANALISIS.G01, LEN.VER.ANALISIS.G01, LEN.VER.ANALISIS.G03)  
  Ejemplo: ids: `LEN.VER.ANALISIS.G02@d1#2`, `LEN.VER.ANALISIS.G03@d1#53`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Analiza la forma verbal «P» (P P). ‖ ruedas ‖ Futuro P · N.ª · N.ª · N.ª · P · P · P P P · Plural · Singular · Subjuntiv»)  
  Ejemplo: `LEN.VER.ANALISIS.G02@d1#0` «Analiza la forma verbal «regalas» (verbo regalar).» → **Persona: 2.ª \| Número: Singular \| Tiempo: Presente \| Modo: Indicativo** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]
- 🟡 **B5 Banco repetido en una ronda de 10:** 1 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:saludo en LEN.VER.ANALISIS.G02@d1#143, LEN.VER.ANALISIS.G02@d1#144)
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.VER.ANALISIS.G02@d1#0` «Analiza la forma verbal «regalas» (verbo regalar).» → **Persona: 2.ª \| Número: Singular \| Tiempo: Presente \| Modo: Indicativo** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]

### 🔴 LEN.VER.ANALISIS.G03 · LEN.VER.ANALISIS · analisisVerbal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 25%, n2 14%, n3 9%, n4 5%, n5 5%, n6 6%; 408 ítems idénticos en otra plantilla (LEN.VER.ANALISIS.G02, LEN.VER.ANALISIS.G01, LEN.VER.ANALISIS.G01, LEN.VER.ANALISIS.G02)  
  Ejemplo: ids: `LEN.VER.ANALISIS.G02@d1#2`, `LEN.VER.ANALISIS.G03@d1#53`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Analiza la forma verbal «P» (P P). ‖ ruedas ‖ Futuro P · N.ª · N.ª · N.ª · P · P · P P P · Plural · Singular · Subjuntiv»)  
  Ejemplo: `LEN.VER.ANALISIS.G03@d1#0` «Analiza la forma verbal «trabaja» (verbo trabajar).» → **Persona: 3.ª \| Número: Singular \| Tiempo: Presente \| Modo: Indicativo** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]

### 🔴 LEN.VER.ANALISIS.G04 · LEN.VER.ANALISIS · analisisVerbal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 29%, n2 14%, n3 12%, n4 6%, n5 7%, n6 4%; 425 ítems idénticos en otra plantilla (LEN.VER.ANALISIS.G05, LEN.VER.ANALISIS.G06, LEN.VER.ANALISIS.G05, LEN.VER.ANALISIS.G06)  
  Ejemplo: ids: `LEN.VER.ANALISIS.G04@d1#123`, `LEN.VER.ANALISIS.G05@d1#40`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Analiza la forma verbal «P» (P P). ‖ ruedas ‖ Compuesta · Futuro P · N.ª · N.ª · N.ª · P · P · P · P · P · P P P · Plura»)  
  Ejemplo: `LEN.VER.ANALISIS.G04@d1#0` «Analiza la forma verbal «caminó» (verbo caminar).» → **Persona: 3.ª \| Número: Singular \| Tiempo: Pretérito perfecto simple \| Modo: Indicativo \| Aspecto: Perfecto \| Forma: Simple** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]

### 🔴 LEN.VER.ANALISIS.G05 · LEN.VER.ANALISIS · analisisVerbal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 30%, n2 11%, n3 10%, n4 2%, n5 2%, n6 3%; 408 ítems idénticos en otra plantilla (LEN.VER.ANALISIS.G04, LEN.VER.ANALISIS.G06, LEN.VER.ANALISIS.G04, LEN.VER.ANALISIS.G06)  
  Ejemplo: ids: `LEN.VER.ANALISIS.G04@d1#123`, `LEN.VER.ANALISIS.G05@d1#40`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Analiza la forma verbal «P» (P P). ‖ ruedas ‖ Compuesta · Futuro P · N.ª · N.ª · N.ª · P · P · P · P · P · P P P · Plura»)  
  Ejemplo: `LEN.VER.ANALISIS.G05@d1#0` «Analiza la forma verbal «prepararon» (verbo preparar).» → **Persona: 3.ª \| Número: Plural \| Tiempo: Pretérito perfecto simple \| Modo: Indicativo \| Aspecto: Perfecto \| Forma: Simple** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]

### 🔴 LEN.VER.ANALISIS.G06 · LEN.VER.ANALISIS · analisisVerbal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 24%, n2 14%, n3 8%, n4 8%, n5 2%, n6 5%; 396 ítems idénticos en otra plantilla (LEN.VER.ANALISIS.G04, LEN.VER.ANALISIS.G05, LEN.VER.ANALISIS.G04, LEN.VER.ANALISIS.G05)  
  Ejemplo: ids: `LEN.VER.ANALISIS.G04@d1#15`, `LEN.VER.ANALISIS.G06@d1#117`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Analiza la forma verbal «P» (P P). ‖ ruedas ‖ Compuesta · Futuro P · N.ª · N.ª · N.ª · P · P · P · P · P · P P P · Plura»)  
  Ejemplo: `LEN.VER.ANALISIS.G06@d1#0` «Analiza la forma verbal «bailasteis» (verbo bailar).» → **Persona: 2.ª \| Número: Plural \| Tiempo: Pretérito perfecto simple \| Modo: Indicativo \| Aspecto: Perfecto \| Forma: Simple** [1.ª · 2.ª · 3.ª · Singular · Plural · Presente]
- 🟡 **B5 Banco repetido en una ronda de 10:** 1 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:presto en LEN.VER.ANALISIS.G06@d2#157, LEN.VER.ANALISIS.G06@d2#158)

### 🔴 MAT.DIV.MCD.G01 · MAT.DIV.MCD · mcmMcd (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 111 veces: «Queremos repartir N caramelos de fresa y N de P en bolsas iguales (todas con los mismos caramelos de P P) P que P ningun»)  
  Ejemplo: `MAT.DIV.MCD.G01@d1#4` «Queremos repartir 8 caramelos de fresa y 10 de limón en bolsas iguales (todas con los mismos caramelos de cada sabor) sin que sobre ninguno. ¿Cuántas bolsas, como máximo, podemos hacer?» → **2**
- 🔴 **B3 Respuesta correcta repetida:** nivel 5: «2» es la correcta en el 72% de los ítems (límite 15%)  
  Ejemplo: `MAT.DIV.MCD.G01@d5#0` «Queremos repartir 34 caramelos de fresa y 48 de limón en bolsas iguales (todas con los mismos caramelos de cada sabor) sin que sobre ninguno. ¿Cuántas bolsas, como máximo, podemos hacer?» → **2**

### 🔴 MAT.EST.CENTRAL.G01 · MAT.EST.CENTRAL · estadisticaBasica (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.02 (4 esqueletos en 200 ítems; el más repetido sale 58 veces: «Estos P los puntos de un equipo en N partidos: N; N; N; N; N. ¿Cuál es la rango? ‖ numerico ‖ »)  
  Ejemplo: `MAT.EST.CENTRAL.G01@d1#2` «Estos son los puntos de un equipo en 5 partidos: 7; 4; 10; 6; 9. ¿Cuál es la rango?» → **6**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «8» es la correcta en el 18% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G01@d1#3` «Calcula la rango de estos datos: 8; 1; 9; 2; 8.» → **8**
- 🟡 **E6 Contrato de intento:** 126 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `MAT.EST.CENTRAL.G01@d1#1` «Estos son los puntos de un equipo en 5 partidos: 6; 6; 6; 2; 1. ¿Cuál es la moda?» → **6**

### 🔴 MAT.EST.CENTRAL.G02 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.03 (6 esqueletos en 200 ítems; el más repetido sale 51 veces: «Estas P las notas de un P en N P: N; N; N; N; N. Calcula la P. ‖ numerico ‖ »)  
  Ejemplo: `MAT.EST.CENTRAL.G02@d1#2` «Estas son las notas de un alumno en 5 exámenes: 9; 6; 8; 9; 3. Calcula la media.» → **7**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «5» es la correcta en el 29% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G02@d1#1` «Estos son los minutos que tardó el autobús escolar en llegar durante 5 días: 2; 9; 6; 5; 3. Calcula la media.» → **5**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (4.12) al 5 (3.56) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.CENTRAL.G02@d5#0` «Estos son los kilos de fruta que se gastaron en el comedor durante 8 días: 90; 97; 49; 49; 11; 25; 50; 89. Calcula la media.» → **57,5**

### 🔴 MAT.EST.CENTRAL.G03 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 83 veces: «Estos P los minutos que tardó el P escolar en P durante N P: N; N; N; N; N; N; N. ¿Cuál es la P? ‖ eleccion ‖ Las dos: N»)  
  Ejemplo: `MAT.EST.CENTRAL.G03@d1#0` «Estos son los minutos que tardó el autobús escolar en llegar durante 7 días: 2; 1; 2; 8; 3; 5; 7. ¿Cuál es la moda?» → **2** [2 · 8 · Las dos: 2 y 8]
- 🟡 **B3 Respuesta correcta repetida:** nivel 4: «6» es la correcta en el 22% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G03@d4#3` «Temperatura a mediodía durante varios días de invierno (en °C): 5 °C → 2 días · 6 °C → 7 días · 7 °C → 3 días · 8 °C → 5 días · 9 °C → 3 días. ¿Cuál es la moda?» → **6** [Las dos: 6 y 8 · 9 · 6]

### 🔴 MAT.EST.CENTRAL.G04 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.03 (6 esqueletos en 200 ítems; el más repetido sale 42 veces: «Estos P los puntos de un equipo en N partidos: N; N; N; N; N. Calcula la P. ‖ numerico ‖ »)  
  Ejemplo: `MAT.EST.CENTRAL.G04@d1#3` «Estos son los puntos de un equipo en 5 partidos: 1; 8; 6; 10; 9. Calcula la mediana.» → **8**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «5» es la correcta en el 20% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G04@d1#9` «Estos son los puntos de un equipo en 5 partidos: 1; 5; 9; 9; 1. Calcula la mediana.» → **5**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (4.15) al 5 (3.55) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.CENTRAL.G04@d5#0` «Estos son los libros que ha leído cada alumno de un grupo de 8: 87; 88; 40; 65; 56; 60; 73; 23. Calcula la mediana.» → **62,5**

### 🔴 MAT.EST.CENTRAL.G05 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 6: 0.04 (8 esqueletos en 200 ítems; el más repetido sale 36 veces: «P que dedican a P P semana los alumnos de un curso: N P → N alumnos · N P → N alumnos · N P → N alumnos · N P → N alumno»)  
  Ejemplo: `MAT.EST.CENTRAL.G05@d6#3` «Horas que dedican a leer cada semana los alumnos de un curso: 0,5 horas → 3 alumnos · 3 horas → 14 alumnos · 4 horas → 9 alumnos · 5,5 horas → 7 alumnos · 6 horas → 7 alumnos. Calcula la media.» → **4**
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «3» es la correcta en el 42% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G05@d1#1` «Horas que dedican a leer cada semana los alumnos de un curso: 0 horas → 1 alumno · 3 horas → 2 alumnos · 4 horas → 3 alumnos. Calcula la media.» → **3**

### 🔴 MAT.EST.CENTRAL.G06 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.03 (6 esqueletos en 200 ítems; el más repetido sale 42 veces: «Estos P los minutos que tardó el P escolar en P durante N P: N; N; N; N; N. Calcula el rango. ‖ numerico ‖ »)  
  Ejemplo: `MAT.EST.CENTRAL.G06@d1#0` «Estos son los minutos que tardó el autobús escolar en llegar durante 5 días: 6; 3; 3; 6; 10. Calcula el rango.» → **7**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «8» es la correcta en el 24% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G06@d1#4` «Estas son las notas de un alumno en 5 exámenes: 4; 1; 9; 5; 4. Calcula el rango.» → **8**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (4.13) al 5 (3.54) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.CENTRAL.G06@d5#0` «Estos son los minutos que tardó el autobús escolar en llegar durante 8 días: 94; 53; 90; 20; 49; 13; 29; 20. Calcula el rango.» → **81**

### 🔴 MAT.EST.CENTRAL.G07 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 4: 0.04 (9 esqueletos en 200 ítems; el más repetido sale 63 veces: «Libros prestados P P en la P del P: N libros → N P · N libros → N P · N libros → N P · N libros → N P · N libros → N P. »)  
  Ejemplo: `MAT.EST.CENTRAL.G07@d4#2` «Libros prestados cada día en la biblioteca del colegio: 4 libros → 4 días · 5 libros → 7 días · 6 libros → 4 días · 7 libros → 3 días · 9 libros → 3 días. Calcula la mediana.» → **5**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «0» es la correcta en el 40% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G07@d1#8` «Temperatura a mediodía durante varios días de invierno (en °C): 0 °C → 4 días · 1 °C → 2 días · 2 °C → 1 día. Calcula la mediana.» → **0**

### 🔴 MAT.EST.CENTRAL.G08 · MAT.EST.CENTRAL · medidasCentrales (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 4: 0.04 (8 esqueletos en 200 ítems; el más repetido sale 63 veces: «Libros prestados P P en la P del P: N libros → N P · N libros → N P · N libros → N P · N libros → N P · N libros → N P. »)  
  Ejemplo: `MAT.EST.CENTRAL.G08@d4#1` «Libros prestados cada día en la biblioteca del colegio: 4 libros → 6 días · 5 libros → 3 días · 6 libros → 5 días · 8 libros → 4 días · 9 libros → 3 días. Calcula el rango.» → **5**
- 🔴 **B3 Respuesta correcta repetida:** nivel 4: «4» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `MAT.EST.CENTRAL.G08@d4#0` «Temperatura a mediodía durante varios días de invierno (en °C): 5 °C → 5 días · 6 °C → 5 días · 7 °C → 3 días · 8 °C → 5 días · 9 °C → 10 días. Calcula el rango.» → **4**

### 🔴 MAT.EST.FREC.G01 · MAT.EST.FREC · frecuencias (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 54%, n2 20%, n3 4%, n4 1%, n5 29%, n6 18%; 458 ítems idénticos en otra plantilla (MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G06)  
  Ejemplo: ids: `MAT.EST.FREC.G01@d1#0`, `MAT.EST.FREC.G02@d1#125`, `MAT.EST.FREC.G03@d1#101`, `MAT.EST.FREC.G04@d1#10`, `MAT.EST.FREC.G05@d1#54`, `MAT.EST.FREC.G06@d1#19`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P los datos y P la frecuencia absoluta de P P. ‖ frecuencias ‖  ‖ tabla Frecuencia absoluta cat3 dadas1 barras »)  
  Ejemplo: `MAT.EST.FREC.G01@d1#0` «Cuenta los datos y completa la frecuencia absoluta de cada categoría.» → **c1_absoluta=3 \| c2_absoluta=6 \| c3_absoluta=2**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.58) al 5 (3.65) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.FREC.G01@d5#0` «Lee el gráfico de barras y responde.» → **36 %**

### 🔴 MAT.EST.FREC.G02 · MAT.EST.FREC · frecuencias (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 55%, n2 30%, n3 4%, n4 2%, n5 34%, n6 18%; 431 ítems idénticos en otra plantilla (MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05)  
  Ejemplo: ids: `MAT.EST.FREC.G01@d1#0`, `MAT.EST.FREC.G02@d1#125`, `MAT.EST.FREC.G03@d1#101`, `MAT.EST.FREC.G04@d1#10`, `MAT.EST.FREC.G05@d1#54`, `MAT.EST.FREC.G06@d1#19`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P los datos y P la frecuencia absoluta de P P. ‖ frecuencias ‖  ‖ tabla Frecuencia absoluta cat3 dadas1 barras »)  
  Ejemplo: `MAT.EST.FREC.G02@d1#0` «Cuenta los datos y completa la frecuencia absoluta de cada categoría.» → **c1_absoluta=7 \| c2_absoluta=1 \| c3_absoluta=3**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.65) al 5 (3.65) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.FREC.G02@d5#0` «Lee el gráfico de barras y responde.» → **22/200**

### 🔴 MAT.EST.FREC.G03 · MAT.EST.FREC · frecuencias (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 54%, n2 27%, n3 10%, n4 2%, n5 22%, n6 15%; 445 ítems idénticos en otra plantilla (MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05)  
  Ejemplo: ids: `MAT.EST.FREC.G01@d1#0`, `MAT.EST.FREC.G02@d1#125`, `MAT.EST.FREC.G03@d1#101`, `MAT.EST.FREC.G04@d1#10`, `MAT.EST.FREC.G05@d1#54`, `MAT.EST.FREC.G06@d1#19`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P los datos y P la frecuencia absoluta de P P. ‖ frecuencias ‖  ‖ tabla Frecuencia absoluta cat3 dadas1 barras »)  
  Ejemplo: `MAT.EST.FREC.G03@d1#0` «Cuenta los datos y completa la frecuencia absoluta de cada categoría.» → **c1_absoluta=1 \| c2_absoluta=2 \| c3_absoluta=6**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.70) al 5 (3.65) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.FREC.G03@d5#0` «Lee el gráfico de barras y responde.» → **10/20**

### 🔴 MAT.EST.FREC.G04 · MAT.EST.FREC · frecuencias (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 56%, n2 21%, n3 6%, n4 2%, n5 32%, n6 15%; 438 ítems idénticos en otra plantilla (MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05)  
  Ejemplo: ids: `MAT.EST.FREC.G01@d1#0`, `MAT.EST.FREC.G02@d1#125`, `MAT.EST.FREC.G03@d1#101`, `MAT.EST.FREC.G04@d1#10`, `MAT.EST.FREC.G05@d1#54`, `MAT.EST.FREC.G06@d1#19`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P los datos y P la frecuencia absoluta de P P. ‖ frecuencias ‖  ‖ tabla Frecuencia absoluta cat3 dadas1 barras »)  
  Ejemplo: `MAT.EST.FREC.G04@d1#0` «Cuenta los datos y completa la frecuencia absoluta de cada categoría.» → **c1_absoluta=2 \| c2_absoluta=1 \| c3_absoluta=6**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.71) al 5 (3.65) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.FREC.G04@d5#0` «Lee el gráfico de barras y responde.» → **3 alumnos**

### 🔴 MAT.EST.FREC.G05 · MAT.EST.FREC · frecuencias (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 60%, n2 26%, n3 6%, n4 4%, n5 30%, n6 18%; 434 ítems idénticos en otra plantilla (MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G06, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G06, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04)  
  Ejemplo: ids: `MAT.EST.FREC.G01@d1#0`, `MAT.EST.FREC.G02@d1#125`, `MAT.EST.FREC.G03@d1#101`, `MAT.EST.FREC.G04@d1#10`, `MAT.EST.FREC.G05@d1#54`, `MAT.EST.FREC.G06@d1#19`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P los datos y P la frecuencia absoluta de P P. ‖ frecuencias ‖  ‖ tabla Frecuencia absoluta cat3 dadas1 barras »)  
  Ejemplo: `MAT.EST.FREC.G05@d1#0` «Cuenta los datos y completa la frecuencia absoluta de cada categoría.» → **c1_absoluta=6 \| c2_absoluta=1 \| c3_absoluta=5**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.67) al 5 (3.65) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.FREC.G05@d5#0` «Lee el gráfico de barras y responde.» → **28 %**

### 🔴 MAT.EST.FREC.G06 · MAT.EST.FREC · frecuencias (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 58%, n2 29%, n3 4%, n4 2%, n5 32%, n6 16%; 445 ítems idénticos en otra plantilla (MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G04, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G01, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G01, MAT.EST.FREC.G03, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G03, MAT.EST.FREC.G03, MAT.EST.FREC.G04, MAT.EST.FREC.G05, MAT.EST.FREC.G01, MAT.EST.FREC.G02, MAT.EST.FREC.G05)  
  Ejemplo: ids: `MAT.EST.FREC.G01@d1#0`, `MAT.EST.FREC.G02@d1#125`, `MAT.EST.FREC.G03@d1#101`, `MAT.EST.FREC.G04@d1#10`, `MAT.EST.FREC.G05@d1#54`, `MAT.EST.FREC.G06@d1#19`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P los datos y P la frecuencia absoluta de P P. ‖ frecuencias ‖  ‖ tabla Frecuencia absoluta cat3 dadas1 barras »)  
  Ejemplo: `MAT.EST.FREC.G06@d1#0` «Cuenta los datos y completa la frecuencia absoluta de cada categoría.» → **c1_absoluta=2 \| c2_absoluta=6 \| c3_absoluta=1**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (7.66) al 5 (3.65) (la otra medida sí sube)  
  Ejemplo: `MAT.EST.FREC.G06@d5#0` «Lee el gráfico de barras y responde.» → **5 %**

### 🔴 MAT.GEO.AREA.G01 · MAT.GEO.AREA · areaCompuesta (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 86%, n2 88%, n3 94%, n4 90%, n5 98%, n6 90%; 109 ítems idénticos en otra plantilla (MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G02, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G04, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, estático:MAT.GEO.AREA, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G05, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d1#169`, `MAT.GEO.AREA.G02@d1#57`, `MAT.GEO.AREA.G03@d1#192`, `MAT.GEO.AREA.G04@d1#179`, `MAT.GEO.AREA.G05@d1#198`, `MAT.GEO.AREA.G06@d1#182`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de una pieza de cartulina con P forma. ‖ figuraArea ‖  ‖ área restar2,sumar2,sumar2 c4»)  
  Ejemplo: `MAT.GEO.AREA.G01@d1#0` «Calcula el área de una pieza de cartulina con esta forma.» → **2.**
- 🟡 **B3 Respuesta correcta repetida:** nivel 3: «12.» es la correcta en el 22% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.G01@d3#1` «Calcula el área de la fachada de esta casa de juguete.» → **12.**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.45) al 6 (4.75) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.AREA.G01@d6#0` «Calcula el área de un patio con esta forma. Algunas medidas están en centímetros y otras en metros: da el resultado en m².» → **9.**

### 🔴 MAT.GEO.AREA.G02 · MAT.GEO.AREA · areaCompuesta (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 85%, n2 90%, n3 94%, n4 90%, n5 98%, n6 90%; 109 ítems idénticos en otra plantilla (MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G01, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G03, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, estático:MAT.GEO.AREA, MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d1#169`, `MAT.GEO.AREA.G02@d1#57`, `MAT.GEO.AREA.G03@d1#192`, `MAT.GEO.AREA.G04@d1#179`, `MAT.GEO.AREA.G05@d1#198`, `MAT.GEO.AREA.G06@d1#182`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de una pieza de cartulina con P forma. ‖ figuraArea ‖  ‖ área restar2,sumar2,sumar2 c4»)  
  Ejemplo: `MAT.GEO.AREA.G02@d1#0` «Calcula el área de una pieza de cartulina con esta forma.» → **12.**
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «56,52.» es la correcta en el 22% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.G02@d5#1` «Un escenario tiene esta forma. Calcula su área (toma π = 3,14).» → **56,52.**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.45) al 6 (4.75) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.AREA.G02@d6#0` «Calcula el área de un patio con esta forma. Algunas medidas están en centímetros y otras en metros: da el resultado en m².» → **9.**

### 🔴 MAT.GEO.AREA.G03 · MAT.GEO.AREA · areaCompuesta (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 86%, n2 88%, n3 94%, n4 90%, n5 98%, n6 90%; 106 ítems idénticos en otra plantilla (MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G02, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, estático:MAT.GEO.AREA, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G01, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G05)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d1#169`, `MAT.GEO.AREA.G02@d1#57`, `MAT.GEO.AREA.G03@d1#192`, `MAT.GEO.AREA.G04@d1#179`, `MAT.GEO.AREA.G05@d1#198`, `MAT.GEO.AREA.G06@d1#182`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de una pieza de cartulina con P forma. ‖ figuraArea ‖  ‖ área restar2,sumar2,sumar2 c4»)  
  Ejemplo: `MAT.GEO.AREA.G03@d1#0` «Calcula el área de una pieza de cartulina con esta forma.» → **5.**
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «6,28.» es la correcta en el 25% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.G03@d5#0` «Un escenario tiene esta forma. Calcula su área (toma π = 3,14).» → **6,28.**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.45) al 6 (4.75) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.AREA.G03@d6#0` «Calcula el área de un patio con esta forma. Algunas medidas están en centímetros y otras en metros: da el resultado en m².» → **9.**

### 🔴 MAT.GEO.AREA.G04 · MAT.GEO.AREA · areaCompuesta (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 86%, n2 90%, n3 94%, n4 90%, n5 98%, n6 90%; 106 ítems idénticos en otra plantilla (MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06, estático:MAT.GEO.AREA, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G01, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G06, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d1#169`, `MAT.GEO.AREA.G02@d1#57`, `MAT.GEO.AREA.G03@d1#192`, `MAT.GEO.AREA.G04@d1#179`, `MAT.GEO.AREA.G05@d1#198`, `MAT.GEO.AREA.G06@d1#182`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de una pieza de cartulina con P forma. ‖ figuraArea ‖  ‖ área restar2,sumar2,sumar2 c4»)  
  Ejemplo: `MAT.GEO.AREA.G04@d1#0` «Calcula el área de una pieza de cartulina con esta forma.» → **35.**
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «56,52.» es la correcta en el 22% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.G04@d5#10` «Un escenario tiene esta forma. Calcula su área (toma π = 3,14).» → **56,52.**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.45) al 6 (4.75) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.AREA.G04@d6#0` «Calcula el área de un patio con esta forma. Algunas medidas están en centímetros y otras en metros: da el resultado en m².» → **9.**

### 🔴 MAT.GEO.AREA.G05 · MAT.GEO.AREA · areaCompuesta (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 86%, n2 89%, n3 94%, n4 90%, n5 98%, n6 90%; 105 ítems idénticos en otra plantilla (MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G06, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G06, estático:MAT.GEO.AREA, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G03)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d1#169`, `MAT.GEO.AREA.G02@d1#57`, `MAT.GEO.AREA.G03@d1#192`, `MAT.GEO.AREA.G04@d1#179`, `MAT.GEO.AREA.G05@d1#198`, `MAT.GEO.AREA.G06@d1#182`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de una pieza de cartulina con P forma. ‖ figuraArea ‖  ‖ área restar2,sumar2,sumar2 c4»)  
  Ejemplo: `MAT.GEO.AREA.G05@d1#0` «Calcula el área de una pieza de cartulina con esta forma.» → **12.**
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «25,12.» es la correcta en el 24% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.G05@d5#0` «Un escenario tiene esta forma. Calcula su área (toma π = 3,14).» → **25,12.**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.45) al 6 (4.75) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.AREA.G05@d6#0` «Calcula el área de un patio con esta forma. Algunas medidas están en centímetros y otras en metros: da el resultado en m².» → **25.**

### 🔴 MAT.GEO.AREA.G06 · MAT.GEO.AREA · areaCompuesta (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 86%, n2 90%, n3 94%, n4 90%, n5 98%, n6 91%; 103 ítems idénticos en otra plantilla (MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G05, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, estático:MAT.GEO.AREA, MAT.GEO.AREA.G01, MAT.GEO.AREA.G04, MAT.GEO.AREA.G01, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d1#169`, `MAT.GEO.AREA.G02@d1#57`, `MAT.GEO.AREA.G03@d1#192`, `MAT.GEO.AREA.G04@d1#179`, `MAT.GEO.AREA.G05@d1#198`, `MAT.GEO.AREA.G06@d1#182`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de una pieza de cartulina con P forma. ‖ figuraArea ‖  ‖ área restar2,sumar2,sumar2 c4»)  
  Ejemplo: `MAT.GEO.AREA.G06@d1#0` «Calcula el área de una pieza de cartulina con esta forma.» → **9.**
- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «56,52.» es la correcta en el 24% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.G06@d5#3` «Un escenario tiene esta forma. Calcula su área (toma π = 3,14).» → **56,52.**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.45) al 6 (4.75) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.AREA.G06@d6#0` «Calcula el área de un patio con esta forma. Algunas medidas están en centímetros y otras en metros: da el resultado en m².» → **9.**

### 🔴 MAT.GEO.VOL.G01 · MAT.GEO.VOL · volumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 93%, n2 38%, n3 16%, n4 24%, n5 16%, n6 37%; 617 ítems idénticos en otra plantilla (MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04)  
  Ejemplo: ids: `MAT.GEO.VOL.G01@d1#194`, `MAT.GEO.VOL.G02@d1#198`, `MAT.GEO.VOL.G03@d1#199`, `MAT.GEO.VOL.G04@d1#198`, `MAT.GEO.VOL.G05@d1#192`, `MAT.GEO.VOL.G06@d1#191`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P ortoedro P P con cubos de N cm de arista. ¿Cuál es P P? ‖ figuraVolumen ‖  ‖ volumen ortoedro campos2»)  
  Ejemplo: `MAT.GEO.VOL.G01@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **24 cm³**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «24 cm³» es la correcta en el 18% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.VOL.G01@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **24 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 1 (4.00) al 2 (3.48) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.VOL.G01@d2#0` «Calcula el volumen de un ladrillo de juguete con forma de ortoedro.» → **12 cm³**

### 🔴 MAT.GEO.VOL.G02 · MAT.GEO.VOL · volumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 93%, n2 36%, n3 17%, n4 20%, n5 12%, n6 34%; 638 ítems idénticos en otra plantilla (MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06)  
  Ejemplo: ids: `MAT.GEO.VOL.G01@d1#194`, `MAT.GEO.VOL.G02@d1#198`, `MAT.GEO.VOL.G03@d1#199`, `MAT.GEO.VOL.G04@d1#198`, `MAT.GEO.VOL.G05@d1#192`, `MAT.GEO.VOL.G06@d1#191`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P ortoedro P P con cubos de N cm de arista. ¿Cuál es P P? ‖ figuraVolumen ‖  ‖ volumen ortoedro campos2»)  
  Ejemplo: `MAT.GEO.VOL.G02@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **8 cm³**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «24 cm³» es la correcta en el 26% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.VOL.G02@d1#3` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **24 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 1 (4.00) al 2 (3.48) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.VOL.G02@d2#0` «Calcula el volumen de un ladrillo de juguete con forma de ortoedro.» → **210 cm³**

### 🔴 MAT.GEO.VOL.G03 · MAT.GEO.VOL · volumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 93%, n2 34%, n3 19%, n4 17%, n5 10%, n6 36%; 628 ítems idénticos en otra plantilla (MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G01, MAT.GEO.VOL.G01, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06)  
  Ejemplo: ids: `MAT.GEO.VOL.G01@d1#194`, `MAT.GEO.VOL.G02@d1#198`, `MAT.GEO.VOL.G03@d1#199`, `MAT.GEO.VOL.G04@d1#198`, `MAT.GEO.VOL.G05@d1#192`, `MAT.GEO.VOL.G06@d1#191`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P ortoedro P P con cubos de N cm de arista. ¿Cuál es P P? ‖ figuraVolumen ‖  ‖ volumen ortoedro campos2»)  
  Ejemplo: `MAT.GEO.VOL.G03@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **18 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 1 (4.00) al 2 (3.48) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.VOL.G03@d2#0` «Calcula el volumen de un estuche con forma de ortoedro.» → **125 cm³**

### 🔴 MAT.GEO.VOL.G04 · MAT.GEO.VOL · volumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 93%, n2 32%, n3 19%, n4 22%, n5 10%, n6 36%; 627 ítems idénticos en otra plantilla (MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G02, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03)  
  Ejemplo: ids: `MAT.GEO.VOL.G01@d1#194`, `MAT.GEO.VOL.G02@d1#198`, `MAT.GEO.VOL.G03@d1#199`, `MAT.GEO.VOL.G04@d1#198`, `MAT.GEO.VOL.G05@d1#192`, `MAT.GEO.VOL.G06@d1#191`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P ortoedro P P con cubos de N cm de arista. ¿Cuál es P P? ‖ figuraVolumen ‖  ‖ volumen ortoedro campos2»)  
  Ejemplo: `MAT.GEO.VOL.G04@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **18 cm³**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «24 cm³» es la correcta en el 18% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.VOL.G04@d1#3` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **24 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 1 (4.00) al 2 (3.48) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.VOL.G04@d2#0` «Calcula el volumen de una caja de galletas con forma de ortoedro.» → **210 cm³**

### 🔴 MAT.GEO.VOL.G05 · MAT.GEO.VOL · volumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 93%, n2 30%, n3 12%, n4 18%, n5 12%, n6 38%; 657 ítems idénticos en otra plantilla (MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G06, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G06)  
  Ejemplo: ids: `MAT.GEO.VOL.G01@d1#194`, `MAT.GEO.VOL.G02@d1#198`, `MAT.GEO.VOL.G03@d1#199`, `MAT.GEO.VOL.G04@d1#198`, `MAT.GEO.VOL.G05@d1#192`, `MAT.GEO.VOL.G06@d1#191`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P ortoedro P P con cubos de N cm de arista. ¿Cuál es P P? ‖ figuraVolumen ‖  ‖ volumen ortoedro campos2»)  
  Ejemplo: `MAT.GEO.VOL.G05@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **8 cm³**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «24 cm³» es la correcta en el 17% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.VOL.G05@d1#5` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **24 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 1 (4.00) al 2 (3.48) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.VOL.G05@d2#0` «Calcula el volumen de un estuche con forma de ortoedro.» → **98 cm³**

### 🔴 MAT.GEO.VOL.G06 · MAT.GEO.VOL · volumen (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 93%, n2 36%, n3 18%, n4 18%, n5 8%, n6 32%; 651 ítems idénticos en otra plantilla (MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G04, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G01, MAT.GEO.VOL.G04, MAT.GEO.VOL.G05, MAT.GEO.VOL.G01, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G04, MAT.GEO.VOL.G01, MAT.GEO.VOL.G02, MAT.GEO.VOL.G05, MAT.GEO.VOL.G02, MAT.GEO.VOL.G03, MAT.GEO.VOL.G05)  
  Ejemplo: ids: `MAT.GEO.VOL.G01@d1#194`, `MAT.GEO.VOL.G02@d1#198`, `MAT.GEO.VOL.G03@d1#199`, `MAT.GEO.VOL.G04@d1#198`, `MAT.GEO.VOL.G05@d1#192`, `MAT.GEO.VOL.G06@d1#191`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «P ortoedro P P con cubos de N cm de arista. ¿Cuál es P P? ‖ figuraVolumen ‖  ‖ volumen ortoedro campos2»)  
  Ejemplo: `MAT.GEO.VOL.G06@d1#0` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **36 cm³**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «24 cm³» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.VOL.G06@d1#2` «Este ortoedro está hecho con cubos de 1 cm de arista. ¿Cuál es su volumen?» → **24 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 1 (4.00) al 2 (3.48) (la otra medida sí sube)  
  Ejemplo: `MAT.GEO.VOL.G06@d2#0` «Calcula el volumen de una caja de zapatos con forma de ortoedro.» → **63 cm³**

### 🔴 MAT.NUM.FRAOP.G01 · MAT.NUM.FRAOP · fraccionesOperar (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 28%, n2 43%, n3 10%, n4 1%, n5 0%, n6 6%; 241 ítems idénticos en otra plantilla (MAT.NUM.FRAOP.G02, MAT.NUM.FRAOP.G03, MAT.NUM.FRAOP.G03, MAT.NUM.FRAOP.G02)  
  Ejemplo: ids: `MAT.NUM.FRAOP.G01@d2#193`, `MAT.NUM.FRAOP.G02@d2#93`, `MAT.NUM.FRAOP.G03@d3#9`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 145 veces: «Calcula y simplifica: N + N ‖ numerico ‖ »)  
  Ejemplo: `MAT.NUM.FRAOP.G01@d1#0` «Calcula y simplifica: 3/5 + 1/5» → **4/5**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «1» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `MAT.NUM.FRAOP.G01@d1#3` «Calcula y simplifica: 1/2 + 1/2» → **1**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (4.56) al 3 (4.29) (la otra medida sí sube)  
  Ejemplo: `MAT.NUM.FRAOP.G01@d3#0` «Calcula y simplifica: 2/3 − 1/2» → **1/6**

### 🔴 MAT.NUM.FRAOP.G02 · MAT.NUM.FRAOP · fraccionesOperar (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 28%, n2 45%, n3 10%, n4 0%, n5 2%, n6 6%; 233 ítems idénticos en otra plantilla (MAT.NUM.FRAOP.G01, MAT.NUM.FRAOP.G03, MAT.NUM.FRAOP.G01, MAT.NUM.FRAOP.G03)  
  Ejemplo: ids: `MAT.NUM.FRAOP.G01@d2#193`, `MAT.NUM.FRAOP.G02@d2#93`, `MAT.NUM.FRAOP.G03@d3#9`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 144 veces: «Calcula y simplifica: N + N ‖ numerico ‖ »)  
  Ejemplo: `MAT.NUM.FRAOP.G02@d1#0` «Calcula y simplifica: 2/3 + 2/3» → **4/3**
- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «1» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `MAT.NUM.FRAOP.G02@d1#9` «Calcula y simplifica: 1/5 + 4/5» → **1**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (4.56) al 3 (4.18) (la otra medida sí sube)  
  Ejemplo: `MAT.NUM.FRAOP.G02@d3#0` «Calcula y simplifica: 1/2 × 2/9» → **1/9**

### 🔴 MAT.NUM.FRAOP.G03 · MAT.NUM.FRAOP · fraccionesOperar (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 28%, n2 42%, n3 12%, n4 0%, n5 1%, n6 4%; 236 ítems idénticos en otra plantilla (MAT.NUM.FRAOP.G01, MAT.NUM.FRAOP.G02, MAT.NUM.FRAOP.G01, MAT.NUM.FRAOP.G02)  
  Ejemplo: ids: `MAT.NUM.FRAOP.G01@d2#193`, `MAT.NUM.FRAOP.G02@d2#93`, `MAT.NUM.FRAOP.G03@d3#9`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 150 veces: «Calcula y simplifica: N + N ‖ numerico ‖ »)  
  Ejemplo: `MAT.NUM.FRAOP.G03@d1#2` «Calcula y simplifica: 1/10 + 1/2» → **3/5**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (4.57) al 3 (4.23) (la otra medida sí sube)  
  Ejemplo: `MAT.NUM.FRAOP.G03@d3#0` «Calcula y simplifica: 2/3 × 1/3» → **2/9**

### 🔴 MAT.NUM.FRAPROB.G01 · MAT.NUM.FRAPROB · problemaFraccion (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 9 ítems idénticos en otra plantilla (MAT.NUM.FRAPROB.G02)  
  Ejemplo: ids: `MAT.NUM.FRAPROB.G01@d1#6`, `MAT.NUM.FRAPROB.G02@d1#41`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.04 (7 esqueletos en 200 ítems; el más repetido sale 48 veces: «NOMBRE P N €. Gasta N en un P. ¿Cuánto dinero P queda? ‖ numerico ‖ »)  
  Ejemplo: `MAT.NUM.FRAPROB.G01@d1#1` «Diego tiene 12 €. Gasta 1/2 en un libro. ¿Cuánto dinero le queda?» → **6 €**

### 🔴 MAT.NUM.FRAPROB.G02 · MAT.NUM.FRAPROB · problemaFraccion (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 1%, n3 0%, n4 0%, n5 0%, n6 0%; 9 ítems idénticos en otra plantilla (MAT.NUM.FRAPROB.G01)  
  Ejemplo: ids: `MAT.NUM.FRAPROB.G01@d1#6`, `MAT.NUM.FRAPROB.G02@d1#41`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.04 (7 esqueletos en 200 ítems; el más repetido sale 49 veces: «NOMBRE P N €. Gasta N en un P. ¿Cuánto dinero P queda? ‖ numerico ‖ »)  
  Ejemplo: `MAT.NUM.FRAPROB.G02@d1#0` «Diego tiene 50 €. Gasta 1/5 en un libro. ¿Cuánto dinero le queda?» → **40 €**

### 🔴 MAT.NUM.FRAREP.G01 · MAT.NUM.FRAREP · fraccionBarras (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 95%, n2 79%, n3 89%, n4 89%, n5 95%, n6 78%; 2 ítems idénticos en otra plantilla (estático:MAT.NUM.FRAREP)  
  Ejemplo: ids: `MAT.NUM.FRAREP.G01@d5#184`, `MAT.NUM.FRAREP.0003`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 102 veces: «Representa N: elige en cuántas partes dividir la barra y colorea. ‖ fraccionBarras ‖  ‖ barra colorear»)  
  Ejemplo: `MAT.NUM.FRAREP.G01@d1#0` «Representa 1/3: elige en cuántas partes dividir la barra y colorea.» → **1/3**
- 🔴 **B3 Respuesta correcta repetida:** nivel 5: «1/2» es la correcta en el 56% de los ítems (límite 15%)  
  Ejemplo: `MAT.NUM.FRAREP.G01@d5#0` «Divide la barra y colorea 1/2.» → **1/2**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (2.87) al 6 (2.59); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `MAT.NUM.FRAREP.G01@d6#0` «Representa 0,2: elige en cuántas partes dividir la barra y colorea.» → **1/5**
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 2400 mensajes de error llevan su error típico  
  Ejemplo: `MAT.NUM.FRAREP.G01@d1#0` «Representa 1/3: elige en cuántas partes dividir la barra y colorea.» → **1/3** — mensaje sin error: «La barra se divide en tantas partes iguales como indica el denominador (o en un múltiplo).»

### 🔴 MAT.NUM.ORDEN.G01 · MAT.NUM.ORDEN · ordenarNumeros (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 2 ítems idénticos en otra plantilla (MAT.NUM.ORDEN.G02)  
  Ejemplo: ids: `MAT.NUM.ORDEN.G01@d1#192`, `MAT.NUM.ORDEN.G02@d1#192`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Ordena de P a P. ‖ ordenar ‖ N · N · N · N»)  
  Ejemplo: `MAT.NUM.ORDEN.G01@d1#0` «Ordena de menor a mayor.» → **0,2 < 1,3 < 1,4 < 1,8** [1,3 · 1,8 · 1,4 · 0,2]

### 🔴 MAT.NUM.ORDEN.G02 · MAT.NUM.ORDEN · ordenarNumeros (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 2 ítems idénticos en otra plantilla (MAT.NUM.ORDEN.G01)  
  Ejemplo: ids: `MAT.NUM.ORDEN.G01@d1#192`, `MAT.NUM.ORDEN.G02@d1#192`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Ordena de P a P. ‖ ordenar ‖ N · N · N · N»)  
  Ejemplo: `MAT.NUM.ORDEN.G02@d1#0` «Ordena de menor a mayor.» → **2,3 < 2,4 < 3,3 < 3,7** [2,4 · 3,7 · 3,3 · 2,3]

### 🔴 MAT.OPE.COMB.G01 · MAT.OPE.COMB · operacionesCombinadas (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.03 (5 esqueletos en 200 ítems; el más repetido sale 56 veces: «Ordena los pasos para calcular N × (N + N). ‖ ordenar ‖ Multiplicar: N × N = N · Sumar: N + N = N»)  
  Ejemplo: `MAT.OPE.COMB.G01@d1#1` «Ordena los pasos para calcular 9 × (8 + 3).» → **Sumar: 8 + 3 = 11 < Multiplicar: 9 × 11 = 99** [Sumar: 8 + 3 = 11 · Multiplicar: 9 × 11 = 99]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (27.47) al 6 (12.93) (la otra medida sí sube)  
  Ejemplo: `MAT.OPE.COMB.G01@d6#0` «Ordena los pasos para calcular (1 − 1) × 3/2 + 6/5.» → **Restar: 1 − 1 = 0 < Multiplicar: 0 × 3/2 = 0 < Sumar: 0 + 6/5 = 6/5** [Sumar: 0 + 6/5 = 6/5 · Restar: 1 − 1 = 0 · Multiplicar: 0 × 3/2 = 0]
- 🟡 **F1 Tiempo estimado por ítem:** p90 214 s; 1000 de 1200 ítems pasan de 90 s  
  Ejemplo: `MAT.OPE.COMB.G01@d4#0` «Ordena los pasos para calcular [11 × (5 + 5) − 15] × 6 − [(11 − 11) × 13].» → **Sumar: 5 + 5 = 10 < Multiplicar: 11 × 10 = 110 < Restar: 110 − 15 = 95 < Restar: 11 − 11 = 0 < Multiplicar: 0 × 13 = 0 < Multiplicar: 95 × 6 = 570 < Restar: 570** [Multiplicar: 0 × 13 = 0 · Sumar: 5 + 5 = 10 · Restar: 11 − 11 = 0 · Restar: 570 − 0 = 570 · Multiplicar: 11 × 10 = 110 · Restar: 110 − 15 = 95]

### 🔴 MAT.OPE.COMB.G02 · MAT.OPE.COMB · operacionesCombinadas (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.03 (5 esqueletos en 200 ítems; el más repetido sale 59 veces: «Calcula: N × (N + N) ‖ numerico ‖ »)  
  Ejemplo: `MAT.OPE.COMB.G02@d1#0` «Calcula: 3 × (9 + 8)» → **51**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (11.77) al 6 (6.50) (la otra medida sí sube)  
  Ejemplo: `MAT.OPE.COMB.G02@d6#0` «Calcula: 2/3 + 1/3 × (1 − 6/7)» → **5/7**
- 🟡 **F1 Tiempo estimado por ítem:** p90 92 s; 400 de 1200 ítems pasan de 90 s  
  Ejemplo: `MAT.OPE.COMB.G02@d4#1` «Calcula: [11 × (16 − 12) + 6] × 2 + [(11 + 7) : 2]» → **109**

### 🔴 MAT.OPE.ECUAC.G01 · MAT.OPE.ECUAC · ecuacionLineal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 21%, n2 54%, n3 2%, n4 0%, n5 4%, n6 16%; 281 ítems idénticos en otra plantilla (MAT.OPE.ECUAC.G02, MAT.OPE.ECUAC.G02, MAT.OPE.ECUAC.G03, MAT.OPE.ECUAC.G03)  
  Ejemplo: ids: `MAT.OPE.ECUAC.G01@d1#114`, `MAT.OPE.ECUAC.G02@d1#109`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de x: x + N = N ‖ numerico ‖ »)  
  Ejemplo: `MAT.OPE.ECUAC.G01@d1#0` «Calcula el valor de x: x + 10 = 16» → **6**

### 🔴 MAT.OPE.ECUAC.G02 · MAT.OPE.ECUAC · ecuacionLineal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 19%, n2 54%, n3 1%, n4 0%, n5 5%, n6 16%; 298 ítems idénticos en otra plantilla (MAT.OPE.ECUAC.G01, MAT.OPE.ECUAC.G01, MAT.OPE.ECUAC.G03, MAT.OPE.ECUAC.G03)  
  Ejemplo: ids: `MAT.OPE.ECUAC.G01@d1#114`, `MAT.OPE.ECUAC.G02@d1#109`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de x: x + N = N ‖ numerico ‖ »)  
  Ejemplo: `MAT.OPE.ECUAC.G02@d1#0` «Calcula el valor de x: x + 5 = 13» → **8**

### 🔴 MAT.OPE.ECUAC.G03 · MAT.OPE.ECUAC · ecuacionLineal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 22%, n2 56%, n3 0%, n4 0%, n5 4%, n6 18%; 277 ítems idénticos en otra plantilla (MAT.OPE.ECUAC.G01, MAT.OPE.ECUAC.G02, MAT.OPE.ECUAC.G02, MAT.OPE.ECUAC.G01)  
  Ejemplo: ids: `MAT.OPE.ECUAC.G01@d1#137`, `MAT.OPE.ECUAC.G02@d1#74`, `MAT.OPE.ECUAC.G03@d1#91`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Calcula el P de x: x + N = N ‖ numerico ‖ »)  
  Ejemplo: `MAT.OPE.ECUAC.G03@d1#0` «Calcula el valor de x: x + 1 = 7» → **6**

### 🔴 MAT.OPE.INCOG.G02 · MAT.OPE.INCOG · terminoDesconocido (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 114 veces: «Calcula el P de a: N × a = N ‖ numerico ‖ »)  
  Ejemplo: `MAT.OPE.INCOG.G02@d1#0` «Calcula el valor de a: 5 × a = 20» → **4**

### 🔴 MAT.OPE.JER.G01 · MAT.OPE.JER · operacionesCombinadas (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 110 veces: «Calcula: N + N × N ‖ numerico ‖ »)  
  Ejemplo: `MAT.OPE.JER.G01@d1#0` «Calcula: 6 + 9 × 9» → **87**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (6.82) al 6 (5.52) (la otra medida sí sube)  
  Ejemplo: `MAT.OPE.JER.G01@d6#0` «Calcula: 3/2 − 1/4 + 1/2 × 2/3» → **19/12**

### 🔴 MAT.OPE.JER.G02 · MAT.OPE.JER · operacionesCombinadas (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 108 veces: «Ordena los pasos para calcular N × N + N. ‖ ordenar ‖ Multiplicar: N × N = N · Sumar: N + N = N»)  
  Ejemplo: `MAT.OPE.JER.G02@d1#1` «Ordena los pasos para calcular 7 × 4 + 6.» → **Multiplicar: 7 × 4 = 28 < Sumar: 28 + 6 = 34** [Multiplicar: 7 × 4 = 28 · Sumar: 28 + 6 = 34]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (17.87) al 6 (11.92) (la otra medida sí sube)  
  Ejemplo: `MAT.OPE.JER.G02@d6#0` «Ordena los pasos para calcular 11/8 × 1/3 + 1/3 + 1/3.» → **Multiplicar: 11/8 × 1/3 = 11/24 < Sumar: 11/24 + 1/3 = 19/24 < Sumar: 19/24 + 1/3 = 9/8** [Sumar: 19/24 + 1/3 = 9/8 · Sumar: 11/24 + 1/3 = 19/24 · Multiplicar: 11/8 × 1/3 = 11/24]
- 🟡 **F1 Tiempo estimado por ítem:** p90 137 s; 600 de 1200 ítems pasan de 90 s  
  Ejemplo: `MAT.OPE.JER.G02@d4#0` «Ordena los pasos para calcular 10 + 2 × 5 × 14 − 7 − 15.» → **Multiplicar: 2 × 5 = 10 < Multiplicar: 10 × 14 = 140 < Sumar: 10 + 140 = 150 < Restar: 150 − 7 = 143 < Restar: 143 − 15 = 128** [Multiplicar: 2 × 5 = 10 · Restar: 150 − 7 = 143 · Sumar: 10 + 140 = 150 · Multiplicar: 10 × 14 = 140 · Restar: 143 − 15 = 128]

### 🔴 MAT.POR.CALC.G01 · MAT.POR.CALC · porcentajeDe (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 42%, n2 28%, n3 2%, n4 0%, n5 0%, n6 0%; 133 ítems idénticos en otra plantilla (MAT.POR.CALC.G02)  
  Ejemplo: ids: `MAT.POR.CALC.G01@d1#108`, `MAT.POR.CALC.G02@d1#135`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 5: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 101 veces: «¿Cuánto es el N % de N? ‖ numerico ‖ »)  
  Ejemplo: `MAT.POR.CALC.G01@d5#1` «¿Cuánto es el 44 % de 487?» → **214,28**
- 🟡 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 24 de 1200 ítems (2%); una sola pista (no hay gradación posible)  
  Ejemplo: `MAT.POR.CALC.G01@d1#5` «En el colegio hay 100 alumnos y el 10 % come en el comedor. ¿Cuántos alumnos comen allí?» → **10** — pistas: «El 10 % significa 10 de cada 100.»

### 🔴 MAT.POR.CALC.G02 · MAT.POR.CALC · porcentajeDe (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 38%, n2 25%, n3 3%, n4 0%, n5 0%, n6 0%; 133 ítems idénticos en otra plantilla (MAT.POR.CALC.G01)  
  Ejemplo: ids: `MAT.POR.CALC.G01@d1#108`, `MAT.POR.CALC.G02@d1#135`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 5: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 112 veces: «NOMBRE P gastado el N % de sus N € ahorrados. ¿Cuántos euros P gastado? ‖ numerico ‖ »)  
  Ejemplo: `MAT.POR.CALC.G02@d5#0` «Lucía ha gastado el 52 % de sus 1470 € ahorrados. ¿Cuántos euros ha gastado?» → **764,4 €**

### 🔴 MAT.POR.PROP.G01 · MAT.POR.PROP · reglaDeTres (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 24%, n2 2%, n3 0%, n4 0%, n5 1%, n6 2%; 82 ítems idénticos en otra plantilla (MAT.POR.PROP.G02)  
  Ejemplo: ids: `MAT.POR.PROP.G01@d1#178`, `MAT.POR.PROP.G02@d1#103`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 6: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Un P gasta N l de gasolina P N km y el P cuesta N €. ¿Cuánto cuesta la gasolina para recorrer N km? ‖ numerico ‖ »)  
  Ejemplo: `MAT.POR.PROP.G01@d6#0` «Un coche gasta 5 l de gasolina cada 100 km y el litro cuesta 1,44 €. ¿Cuánto cuesta la gasolina para recorrer 450 km?» → **32,4 €**

### 🔴 MAT.POR.PROP.G02 · MAT.POR.PROP · reglaDeTres (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 24%, n2 2%, n3 0%, n4 0%, n5 2%, n6 0%; 82 ítems idénticos en otra plantilla (MAT.POR.PROP.G01)  
  Ejemplo: ids: `MAT.POR.PROP.G01@d1#178`, `MAT.POR.PROP.G02@d1#103`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 6: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Un P gasta N l de gasolina P N km y el P cuesta N €. ¿Cuánto cuesta la gasolina para recorrer N km? ‖ numerico ‖ »)  
  Ejemplo: `MAT.POR.PROP.G02@d6#0` «Un coche gasta 8,9 l de gasolina cada 100 km y el litro cuesta 1,50 €. ¿Cuánto cuesta la gasolina para recorrer 180 km?» → **24,03 €**

### 🔴 MAT.POR.TOTAL.G01 · MAT.POR.TOTAL · porcentajeDe (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 6: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Tras una rebaja del N %, un P cuesta N €. ¿Cuánto costaba antes de la rebaja? ‖ numerico ‖ »)  
  Ejemplo: `MAT.POR.TOTAL.G01@d6#0` «Tras una rebaja del 35 %, un artículo cuesta 3341 €. ¿Cuánto costaba antes de la rebaja?» → **5140 €**

### 🔴 MAT.POR.VAR.G01 · MAT.POR.VAR · porcentajeDe (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 112 veces: «Un P cuesta N € y P un descuento del N %. ¿Cuánto se paga? ‖ numerico ‖ »)  
  Ejemplo: `MAT.POR.VAR.G01@d1#1` «Un abrigo cuesta 60 € y tiene un descuento del 10 %. ¿Cuánto se paga?» → **54 €**

### 🔴 MAT.POR.VAR.G02 · MAT.POR.VAR · porcentajeDe (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 2: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 95 veces: «Un P cuesta N € y P un descuento del N %. ¿Cuánto se paga? Construye la operación. ‖ construir ‖ N · N · N · N · N · N»)  
  Ejemplo: `MAT.POR.VAR.G02@d2#0` «Un abrigo cuesta 240 € y tiene un descuento del 5 %. ¿Cuánto se paga? Construye la operación.» → **240 € × 0,95 = 228 €** [252 · 0,95 · 12 · 0,05 · 1,05 · 228]

### 🔴 MAT.PRO.LAPLACE.G01 · MAT.PRO.LAPLACE · probabilidadSimple (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 5: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Se lanzan dos dados y se suman los puntos. ¿P probabilidad hay de que la P sea N? Escríbela como fracción. ‖ numerico ‖ »)  
  Ejemplo: `MAT.PRO.LAPLACE.G01@d5#0` «Se lanzan dos dados y se suman los puntos. ¿Qué probabilidad hay de que la suma sea 4? Escríbela como fracción.» → **1/12**
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «1/6» es la correcta en el 52% de los ítems (límite 15%)  
  Ejemplo: `MAT.PRO.LAPLACE.G01@d1#3` «Se lanza un dado de seis caras. ¿Qué probabilidad hay de que salga un 4? Escríbela como fracción.» → **1/6**

### 🔴 MAT.PRO.SUCESOS.G01 · MAT.PRO.SUCESOS · sucesos (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (2 esqueletos en 200 ítems; el más repetido sale 103 veces: «Se lanza un dado de seis caras. Toca P los resultados posibles. ‖ marcarTexto ‖ N · N · N · N · N · N · N · N»)  
  Ejemplo: `MAT.PRO.SUCESOS.G01@d1#1` «Se lanza un dado de seis caras. Toca todos los resultados posibles.» → **1 2 3 4 5 6** [1 · 2 · 3 · 4 · 5 · 6]
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «1 2 3 4 5 6» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `MAT.PRO.SUCESOS.G01@d1#0` «Se lanza un dado de seis caras. Toca todos los resultados posibles.» → **1 2 3 4 5 6** [0 · 1 · 2 · 3 · 4 · 5]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (7.70) al 6 (5.83); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `MAT.PRO.SUCESOS.G01@d6#0` «Se lanzan dos monedas, una de 5 céntimos y otra de 20 céntimos, y se anota qué sale en cada una (primero la de 5 céntimos). Toca todos los resultados posibles.» → **cruz-cara cara-cruz cara-cara cruz-cruz** [cruz-cara · cara · cara-cruz · cara-cara · cruz-cruz · cruz]

### 🔴 MAT.PRO.SUCESOS.G03 · MAT.PRO.SUCESOS · sucesos (aprobado)

- 🟡 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.21 (43 esqueletos en 200 ítems; el más repetido sale 32 veces: «Se lanza un dado de seis caras. A: «P P P P P». ¿Cuál es el suceso contrario de A? ‖ eleccion ‖ Salir un N · Salir un P »)  
  Ejemplo: `MAT.PRO.SUCESOS.G03@d1#6` «Se lanza un dado de seis caras. A: «Salir un número menor que 3». ¿Cuál es el suceso contrario de A?» → **Salir un número mayor o igual que 3** [Salir un número menor que 5 · Salir un número mayor o igual que 3 · Salir un número mayor que 5 · Salir un 6]
- 🔴 **B5 Banco repetido en una ronda de 10:** 107 de 120 rondas de 10 repiten una entrada de banco (p. ej. cita:salir un 4 en MAT.PRO.SUCESOS.G03@d1#1, MAT.PRO.SUCESOS.G03@d1#4)
- 🟡 **C2 Pistas superficiales en la elección:** la correcta es la opción más larga: 69%  
  Ejemplo: `MAT.PRO.SUCESOS.G03@d1#0` «Se lanza un dado de seis caras. A: «Salir un 5». ¿Cuál es el suceso contrario de A?» → **Salir un número distinto de 5** [Salir un número distinto de 5 · Salir un número mayor que 2 · Salir un número menor que 5 · Salir un 4]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (6.69) al 5 (6.25) (la otra medida sí sube)  
  Ejemplo: `MAT.PRO.SUCESOS.G03@d5#0` «Se gira una ruleta de 7 sectores iguales numerados del 1 al 7. A: «Salir un múltiplo de 3». ¿Cuál es el suceso contrario de A?» → **Salir un número que no sea múltiplo de 3** [Salir un 1 · Salir un número que no sea múltiplo de 3 · Salir un número impar menor que 3 · Salir un 1 o un número mayor que 4]

### 🔴 MAT.PRO.SUCESOS.G04 · MAT.PRO.SUCESOS · sucesos (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.04 (9 esqueletos en 200 ítems; el más repetido sale 45 veces: «Se lanza un dado de seis caras. A: «P P P P P». B: «P P P P P». ¿Cómo P A y B? ‖ eleccion ‖ Compatibles: pueden ocurrir »)  
  Ejemplo: `MAT.PRO.SUCESOS.G04@d1#1` «Se lanza un dado de seis caras. A: «Salir un número menor que 5». B: «Salir un número mayor que 3». ¿Cómo son A y B?» → **Compatibles: pueden ocurrir a la vez** [Compatibles: pueden ocurrir a la vez · Incompatibles: no pueden ocurrir a la vez]
- 🔴 **B5 Banco repetido en una ronda de 10:** 100 de 119 rondas de 10 repiten una entrada de banco (p. ej. cita:salir un 3 en MAT.PRO.SUCESOS.G04@d1#12, MAT.PRO.SUCESOS.G04@d1#15)
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (8.28) al 5 (7.33) (la otra medida sí sube)  
  Ejemplo: `MAT.PRO.SUCESOS.G04@d5#0` «Se saca una carta de una baraja española de 40 cartas (oros, copas, espadas y bastos; del 1 al 7, sota, caballo y rey). A: «Sacar una carta de copas». B: «Sacar un as». ¿Cómo son A y B?» → **Compatibles: pueden ocurrir a la vez** [Compatibles: pueden ocurrir a la vez · Incompatibles: no pueden ocurrir a la vez]

### 🔴 MAT.UNI.ESC.G01 · MAT.UNI.ESC · escala (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 80%, n2 70%, n3 52%, n4 11%, n5 54%, n6 29%; 360 ítems idénticos en otra plantilla (MAT.UNI.ESC.G02)  
  Ejemplo: ids: `MAT.UNI.ESC.G01@d1#156`, `MAT.UNI.ESC.G02@d1#198`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «En un plano a escala N:N, una habitación mide N cm de P. ¿Cuántos metros mide en la P? ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.ESC.G01@d1#0` «En un plano a escala 1:100, una habitación mide 40 cm de largo. ¿Cuántos metros mide en la realidad?» → **40 m**
- 🟡 **B3 Respuesta correcta repetida:** nivel 6: «200000» es la correcta en el 19% de los ítems (límite 15%)  
  Ejemplo: `MAT.UNI.ESC.G01@d6#2` «En un mapa, dos pueblos que están a 30 km aparecen separados 15 cm. La escala es 1:n. ¿Cuánto vale n?» → **200000**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.37) al 6 (4.24); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.ESC.G01@d6#0` «En un mapa, dos pueblos que están a 12,5 km aparecen separados 5 cm. La escala es 1:n. ¿Cuánto vale n?» → **250000**

### 🔴 MAT.UNI.ESC.G02 · MAT.UNI.ESC · escala (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 80%, n2 71%, n3 50%, n4 16%, n5 52%, n6 31%; 360 ítems idénticos en otra plantilla (MAT.UNI.ESC.G01)  
  Ejemplo: ids: `MAT.UNI.ESC.G01@d1#156`, `MAT.UNI.ESC.G02@d1#198`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «En un plano a escala N:N, una habitación mide N cm de P. ¿Cuántos metros mide en la P? ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.ESC.G02@d1#0` «En un plano a escala 1:100, una habitación mide 17 cm de largo. ¿Cuántos metros mide en la realidad?» → **17 m**
- 🟡 **B3 Respuesta correcta repetida:** nivel 6: «50000» es la correcta en el 18% de los ítems (límite 15%)  
  Ejemplo: `MAT.UNI.ESC.G02@d6#1` «En un mapa, dos pueblos que están a 3 km aparecen separados 6 cm. La escala es 1:n. ¿Cuánto vale n?» → **50000**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.41) al 6 (4.18); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.ESC.G02@d6#0` «En un mapa, dos pueblos que están a 45 km aparecen separados 9 cm. La escala es 1:n. ¿Cuánto vale n?» → **500000**

### 🔴 MAT.UNI.LMC.G01 · MAT.UNI.LMC · conversionUnidades (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 28%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 71 ítems idénticos en otra plantilla (MAT.UNI.LMC.G02)  
  Ejemplo: ids: `MAT.UNI.LMC.G01@d1#170`, `MAT.UNI.LMC.G02@d1#171`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.07 (14 esqueletos en 200 ítems; el más repetido sale 23 veces: «Expresa N m en cm. ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.LMC.G01@d1#19` «Expresa 3 m en cm.» → **300 cm**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.65) al 6 (4.57) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.LMC.G01@d6#0` «¿Cuántos gramos pesan 2 dal 38 cl de agua? (1 l de agua pesa 1 kg).» → **20380 g**

### 🔴 MAT.UNI.LMC.G02 · MAT.UNI.LMC · conversionUnidades (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 30%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 71 ítems idénticos en otra plantilla (MAT.UNI.LMC.G01)  
  Ejemplo: ids: `MAT.UNI.LMC.G01@d1#170`, `MAT.UNI.LMC.G02@d1#171`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.07 (14 esqueletos en 200 ítems; el más repetido sale 20 veces: «Expresa N km en m. ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.LMC.G02@d1#23` «Expresa 3 km en m.» → **3000 m**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (5.66) al 6 (4.52) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.LMC.G02@d6#0` «¿Cuántos kilogramos pesan 5 dal 19 l de agua? (1 l de agua pesa 1 kg).» → **69 kg**

### 🔴 MAT.UNI.SUP.G01 · MAT.UNI.SUP · conversionUnidades (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 2: 0.05 (10 esqueletos en 200 ítems; el más repetido sale 32 veces: «¿Cuántos cm² P N m²? ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.SUP.G01@d2#5` «¿Cuántos cm² son 416 m²?» → **4160000 cm²**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (7.77) al 6 (4.01) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.SUP.G01@d6#0` «Una finca mide 8 a 61 ca. Expresa su superficie en hm².» → **0,0861 hm²**

### 🔴 MAT.UNI.TIEM.G01 · MAT.UNI.TIEM · sexagesimal (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 2: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «¿Cuántos segundos P N h N min? ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.TIEM.G01@d2#0` «¿Cuántos segundos son 1 h 52 min?» → **6720 s**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (7.89) al 6 (4.15) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.TIEM.G01@d6#0` «Irene sale a las 23:50 y llega a las 6:45. ¿Cuánto dura el viaje? Expresa el resultado en minutos.» → **415 min**
- 🟡 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 17 de 1200 ítems (1%); una sola pista (no hay gradación posible)  
  Ejemplo: `MAT.UNI.TIEM.G01@d1#34` «¿Cuántos segundos son 1 min?» → **60 s** — pistas: «1 h = 60 min y 1 min = 60 s.»

### 🔴 MAT.UNI.TIEM.G02 · MAT.UNI.TIEM · sexagesimal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 28%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 95 ítems idénticos en otra plantilla (MAT.UNI.TIEM.G03)  
  Ejemplo: ids: `MAT.UNI.TIEM.G02@d1#1`, `MAT.UNI.TIEM.G03@d1#29`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Expresa N min en P y minutos. ‖ ruedas ‖ N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N ·»)  
  Ejemplo: `MAT.UNI.TIEM.G02@d1#0` «Expresa 257 min en horas y minutos.» → **Horas: 4 \| Minutos: 17** [0 · 1 · 2 · 3 · 4 · 5]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (48.31) al 3 (29.44) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.TIEM.G02@d3#0` «Suma 2 h 34 min y 3 h 27 min.» → **Horas: 6 \| Minutos: 1** [0 · 1 · 2 · 3 · 4 · 5]

### 🔴 MAT.UNI.TIEM.G03 · MAT.UNI.TIEM · sexagesimal (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 29%, n2 1%, n3 0%, n4 0%, n5 0%, n6 0%; 95 ítems idénticos en otra plantilla (MAT.UNI.TIEM.G02)  
  Ejemplo: ids: `MAT.UNI.TIEM.G02@d1#1`, `MAT.UNI.TIEM.G03@d1#29`
- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.01 (1 esqueletos en 200 ítems; el más repetido sale 200 veces: «Expresa N min en P y minutos. ‖ ruedas ‖ N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N · N ·»)  
  Ejemplo: `MAT.UNI.TIEM.G03@d1#0` «Expresa 126 min en horas y minutos.» → **Horas: 2 \| Minutos: 6** [0 · 1 · 2 · 3 · 4 · 5]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (48.32) al 3 (29.44) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.TIEM.G03@d3#0` «Suma 2 h 30 min y 4 h 39 min.» → **Horas: 7 \| Minutos: 9** [0 · 1 · 2 · 3 · 4 · 5]

### 🔴 MAT.UNI.VOL.G01 · MAT.UNI.VOL · conversionUnidades (aprobado)

- 🔴 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 4: 0.01 (3 esqueletos en 200 ítems; el más repetido sale 76 veces: «Expresa N cm³ N mm³ en cm³. ‖ numerico ‖ »)  
  Ejemplo: `MAT.UNI.VOL.G01@d4#2` «Expresa 6 cm³ 13 mm³ en cm³.» → **6,013 cm³**
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (3.79) al 3 (2.97) (la otra medida sí sube)  
  Ejemplo: `MAT.UNI.VOL.G01@d3#0` «Expresa 51 l en dm³.» → **51 dm³**

### 🟡 LEN.CLA.JUST.G01 · LEN.CLA.JUST · glosario (aprobado)

- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.CLA.JUST.G01@d1#0` «Une cada clase de palabra con su definición.» → **adjetivo → palabra variable que expresa cualidades o estados del sustantivo y concuerda con él \| pronombre → palabra que sustituye al sustantivo o se refiere a ** [pronombre · sustantivo · verbo · adjetivo · palabra que expresa acciones, estados o procesos y varía en persona, número, tie · palabra variable que nombra personas, animales, cosas, lugares o ideas]
- 🟡 **E6 Contrato de intento:** 1200 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.CLA.JUST.G01@d1#0` «Une cada clase de palabra con su definición.» → **adjetivo → palabra variable que expresa cualidades o estados del sustantivo y concuerda con él \| pronombre → palabra que sustituye al sustantivo o se refiere a ** [pronombre · sustantivo · verbo · adjetivo · palabra que expresa acciones, estados o procesos y varía en persona, número, tie · palabra variable que nombra personas, animales, cosas, lugares o ideas]

### 🟡 LEN.CLA.JUST.G02 · LEN.CLA.JUST · glosario (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 4: «pronombre» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `LEN.CLA.JUST.G02@d4#5` «¿A qué clase de palabra corresponde esta definición? «palabra que sustituye al sustantivo o se refiere a personas o cosas sin nombrarlas»» → **pronombre** [adjetivo · conjunción · interjección · pronombre]

### 🟡 LEN.CLA.JUST.G03 · LEN.CLA.JUST · glosario (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «Interjección: palabra invariable que expresa emociones o lla» es la correcta en el 16% de los ítems (límite 15%)  
  Ejemplo: `LEN.CLA.JUST.G03@d1#1` «Define con tus palabras esta clase de palabra: interjección.» → **Interjección: palabra invariable que expresa emociones o llama la atención (¡ay!, ¡oh!, ¡eh!).**

### 🟡 LEN.CLA.SUSTADJ.G01 · LEN.CLA.SUSTADJ · oracionSimple (borrador)

- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (2.14) al 3 (1.99) (la otra medida sí sube)  
  Ejemplo: `LEN.CLA.SUSTADJ.G01@d3#0` «Clasifica cada palabra de «Los médicos caminan en silencio» según su clase.» → **Los → Determinante \| caminan → Verbo \| en → Preposición \| médicos → Sustantivo \| silencio → Sustantivo** [caminan · médicos · silencio · Los · en]

### 🟡 LEN.FOR.CLAS.G01 · LEN.FOR.CLAS · formacion (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 1%, n6 1%; 27 ítems idénticos en otra plantilla (LEN.FOR.CLAS.G02)  
  Ejemplo: ids: `LEN.FOR.CLAS.G01@d1#9`, `LEN.FOR.CLAS.G02@d1#58`
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.FOR.CLAS.G01@d1#0` «Clasifica cada palabra según su formación.» → **cumpleaños → Compuesta \| leche → Primitiva \| pan → Primitiva \| rompecabezas → Compuesta** [cumpleaños · leche · pan · rompecabezas]

### 🟡 LEN.FOR.CLAS.G02 · LEN.FOR.CLAS · formacion (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 2%, n3 0%, n4 1%, n5 0%, n6 1%; 27 ítems idénticos en otra plantilla (LEN.FOR.CLAS.G01)  
  Ejemplo: ids: `LEN.FOR.CLAS.G01@d1#9`, `LEN.FOR.CLAS.G02@d1#58`

### 🟡 LEN.LEX.DICC.G02 · LEN.LEX.DICC · lema (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 5: «decir» es la correcta en el 22% de los ítems (límite 15%)  
  Ejemplo: `LEN.LEX.DICC.G02@d5#0` «¿Qué palabra buscarías en el diccionario para encontrar «diríais»?» → **decir** [decir · decís · dijeran · diríais]

### 🟡 LEN.LEX.POLI.G01 · LEN.LEX.POLI · glosario (aprobado)

- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.LEX.POLI.G01@d1#0` «Une cada término con su definición.» → **antónimos → palabras con significado opuesto \| hiperónimo → palabra de significado general que incluye a otras (flor respecto de rosa) \| hipónimo → palabra de s** [hiperónimo · hipónimo · antónimos · homonimia · coincidencia en la forma de palabras de significados y orígenes distintos · palabras con significado opuesto]
- 🟡 **E6 Contrato de intento:** 1200 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.POLI.G01@d1#0` «Une cada término con su definición.» → **antónimos → palabras con significado opuesto \| hiperónimo → palabra de significado general que incluye a otras (flor respecto de rosa) \| hipónimo → palabra de s** [hiperónimo · hipónimo · antónimos · homonimia · coincidencia en la forma de palabras de significados y orígenes distintos · palabras con significado opuesto]

### 🟡 LEN.LEX.POLI.G02 · LEN.LEX.POLI · glosario (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «antónimos» es la correcta en el 20% de los ítems (límite 15%)  
  Ejemplo: `LEN.LEX.POLI.G02@d1#5` «¿A qué término corresponde esta definición? «palabras con significado opuesto»» → **antónimos** [sinónimos · polisemia · antónimos · homonimia]

### 🟡 LEN.LIT.GEN.G01 · LEN.LIT.GEN · literatura (aprobado)

- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.LIT.GEN.G01@d1#0` «Clasifica cada obra según su género literario.» → **Cinco horas con Mario (Miguel Delibes) → Narrativa \| Frankenstein (Mary Shelley) → Narrativa \| Fábulas literarias (Tomás de Iriarte) → Poesía (lírica) \| Odisea ** [Frankenstein (Mary Shelley) · Odisea (Homero) · Cinco horas con Mario (Miguel Delibes) · Fábulas literarias (Tomás de Iriarte)]

### 🟡 LEN.ORT.HIA.G01 · LEN.ORT.HIA · glosario (aprobado)

- 🟡 **B3 Respuesta correcta repetida:** nivel 1: «diptongo → dos vocales seguidas pronunciadas en la misma síl» es la correcta en el 26% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.HIA.G01@d1#3` «Une cada término con su definición.» → **diptongo → dos vocales seguidas pronunciadas en la misma sílaba \| hiato → dos vocales seguidas pronunciadas en sílabas distintas \| palabra esdrújula → palabra c** [hiato · diptongo · palabra llana · palabra esdrújula · palabra con el acento en la antepenúltima sílaba · dos vocales seguidas pronunciadas en la misma sílaba]
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.ORT.HIA.G01@d1#0` «Une cada término con su definición.» → **diptongo → dos vocales seguidas pronunciadas en la misma sílaba \| palabra aguda → palabra con el acento en la última sílaba \| palabra esdrújula → palabra con el** [diptongo · palabra esdrújula · palabra llana · palabra aguda · palabra con el acento en la antepenúltima sílaba · palabra con el acento en la penúltima sílaba]
- 🟡 **E6 Contrato de intento:** 1200 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.ORT.HIA.G01@d1#0` «Une cada término con su definición.» → **diptongo → dos vocales seguidas pronunciadas en la misma sílaba \| palabra aguda → palabra con el acento en la última sílaba \| palabra esdrújula → palabra con el** [diptongo · palabra esdrújula · palabra llana · palabra aguda · palabra con el acento en la antepenúltima sílaba · palabra con el acento en la penúltima sílaba]

### 🟡 LEN.REC.DEF.G01 · LEN.REC.DEF · recursos (aprobado)

- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.REC.DEF.G01@d1#0` «Une cada recurso literario con su definición.» → **antítesis → contrapone dos ideas o palabras de significado opuesto \| enumeración → acumula elementos de una misma serie \| interrogación retórica → pregunta que ** [metonimia · antítesis · interrogación retórica · enumeración · acumula elementos de una misma serie · contrapone dos ideas o palabras de significado opuesto]
- 🟡 **E6 Contrato de intento:** 1200 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.REC.DEF.G01@d1#0` «Une cada recurso literario con su definición.» → **antítesis → contrapone dos ideas o palabras de significado opuesto \| enumeración → acumula elementos de una misma serie \| interrogación retórica → pregunta que ** [metonimia · antítesis · interrogación retórica · enumeración · acumula elementos de una misma serie · contrapone dos ideas o palabras de significado opuesto]

### 🟡 LEN.SIN.COMPL.G01 · LEN.SIN.COMPL · oracionSimple (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 18%, n2 1%, n3 2%, n4 0%, n5 0%, n6 0%; 61 ítems idénticos en otra plantilla (LEN.SIN.COMPL.G07)  
  Ejemplo: ids: `LEN.SIN.COMPL.G01@d1#138`, `LEN.SIN.COMPL.G07@d1#103`
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (7.12) al 3 (6.81) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G01@d3#0` «Analiza la oración capa a capa: verbo, sujeto, predicado y funciones.» → **Sujeto: El…niño \| Predicado verbal: paseaba…mañana. \| Núcleo verbal: paseaba…paseaba \| CC de tiempo: por…mañana.** [El · niño · paseaba · por · la · mañana.]

### 🟡 LEN.SIN.COMPL.G04 · LEN.SIN.COMPL · oracionSimple (aprobado)

- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (7.02) al 6 (5.92) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G04@d6#0` «Clasifica cada grupo de «Por la calle, caminarán las abuelas tranquilas» según su función.» → **Por la calle → CC de lugar \| caminarán → Núcleo verbal \| las abuelas tranquilas → Sujeto** [Por la calle · caminarán · las abuelas tranquilas]
- 🟡 **E3 Pistas graduadas que no regalan la respuesta:** pistas que no van de general a concreta en 2 ítems  
  Ejemplo: `LEN.SIN.COMPL.G04@d2#167` «Clasifica cada grupo de «La alumna mira la bicicleta» según su función.» → **La alumna → Sujeto \| la bicicleta → Complemento directo \| mira → Núcleo verbal** [La alumna · la bicicleta · mira] — pistas: «El sujeto concuerda con el verbo: cambia el número del verbo y mira qué cambia.» / «Pregunta al verbo: «¿qué?» (CD), «¿a quién?» (CI), «¿dónde?», «¿cuándo?», «¿cómo?», «¿con quién?» (CC).»

### 🟡 LEN.SIN.COMPL.G07 · LEN.SIN.COMPL · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 16%, n2 2%, n3 0%, n4 0%, n5 0%, n6 0%; 61 ítems idénticos en otra plantilla (LEN.SIN.COMPL.G01)  
  Ejemplo: ids: `LEN.SIN.COMPL.G01@d1#138`, `LEN.SIN.COMPL.G07@d1#103`
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (7.10) al 3 (6.81) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.COMPL.G07@d3#0` «Analiza la oración capa a capa: verbo, sujeto, predicado y funciones.» → **Sujeto: La…mesa \| Predicado nominal: es…nueva. \| Núcleo (verbo copulativo): es…es \| Atributo: nueva.…nueva.** [La · mesa · es · nueva.]

### 🟡 LEN.SIN.SUJPRED.G01 · LEN.SIN.SUJPRED · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 18%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 155 ítems idénticos en otra plantilla (LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G05)  
  Ejemplo: ids: `LEN.SIN.SUJPRED.G01@d1#6`, `LEN.SIN.SUJPRED.G02@d1#45`
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (7.05) al 3 (6.74) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.SUJPRED.G01@d3#0` «Analiza la oración capa a capa: verbo, sujeto y predicado.» → **Predicado nominal: Pareco…limpia. \| Núcleo (verbo copulativo): Pareco…Pareco** [Pareco · limpia.]

### 🟡 LEN.SIN.SUJPRED.G02 · LEN.SIN.SUJPRED · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 14%, n2 0%, n3 2%, n4 0%, n5 0%, n6 0%; 147 ítems idénticos en otra plantilla (LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G05)  
  Ejemplo: ids: `LEN.SIN.SUJPRED.G01@d1#6`, `LEN.SIN.SUJPRED.G02@d1#45`
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (7.04) al 3 (6.69) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.SUJPRED.G02@d3#0` «Analiza la oración capa a capa: verbo, sujeto y predicado.» → **Predicado verbal: Paseas…parque. \| Núcleo verbal: Paseas…Paseas** [Paseas · en · el · parque.]

### 🟡 LEN.SIN.SUJPRED.G03 · LEN.SIN.SUJPRED · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 18%, n2 1%, n3 1%, n4 0%, n5 0%, n6 0%; 139 ítems idénticos en otra plantilla (LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G05, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G05)  
  Ejemplo: ids: `LEN.SIN.SUJPRED.G03@d1#9`, `LEN.SIN.SUJPRED.G05@d1#89`
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (7.05) al 3 (6.76) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.SUJPRED.G03@d3#0` «Analiza la oración capa a capa: verbo, sujeto y predicado.» → **Sujeto: La…alumna \| Predicado verbal: caminó…hermana. \| Núcleo verbal: caminó…caminó** [La · alumna · caminó · con · su · hermana.]

### 🟡 LEN.SIN.SUJPRED.G04 · LEN.SIN.SUJPRED · oracionSimple (aprobado)

- 🟡 **C2 Pistas superficiales en la elección:** la correcta es la única con otro formato: 64%; solo la correcta comparte palabras con el enunciado: 100%  
  Ejemplo: `LEN.SIN.SUJPRED.G04@d3#0` «En «Los vecinos escucharon a la alumna por la mañana», si «escucharon» pasa a «escuchó», ¿qué grupo tiene que cambiar para que la oración siga siendo correcta?» → **Los vecinos** [a la alumna · Los vecinos · por la mañana]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (6.86) al 6 (6.37); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.SUJPRED.G04@d6#0` «En «El lunes, los cocineros compran las cajas antiguas a la alumna», si «compran» pasa a «compra», ¿qué grupo tiene que cambiar para que la oración siga siendo correcta?» → **los cocineros** [los cocineros · a la alumna · las cajas antiguas · El lunes]

### 🟡 LEN.SIN.SUJPRED.G05 · LEN.SIN.SUJPRED · oracionSimple (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 16%, n2 0%, n3 2%, n4 0%, n5 0%, n6 0%; 148 ítems idénticos en otra plantilla (LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G03, LEN.SIN.SUJPRED.G01, LEN.SIN.SUJPRED.G02, LEN.SIN.SUJPRED.G03)  
  Ejemplo: ids: `LEN.SIN.SUJPRED.G01@d1#9`, `LEN.SIN.SUJPRED.G05@d1#60`
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 2 (7.05) al 3 (6.69) (la otra medida sí sube)  
  Ejemplo: `LEN.SIN.SUJPRED.G05@d3#0` «Analiza la oración capa a capa: verbo, sujeto y predicado.» → **Predicado nominal: Estabas…limpia. \| Núcleo (verbo copulativo): Estabas…Estabas** [Estabas · limpia.]

### 🟡 LEN.VER.NOPERS.G01 · LEN.VER.NOPERS · formasNoPersonales (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 1 ítems idénticos en otra plantilla (LEN.VER.NOPERS.G02)  
  Ejemplo: ids: `LEN.VER.NOPERS.G01@d1#12`, `LEN.VER.NOPERS.G02@d1#199`
- 🟡 **E2 Ejemplo resuelto en el peldaño 1:** peldaño 1 sin ejemplo resuelto (sin pasos)  
  Ejemplo: `LEN.VER.NOPERS.G01@d1#0` «Clasifica cada forma: infinitivo, gerundio o participio.» → **escuchado → Participio \| escuchando → Gerundio \| pintando → Gerundio \| pintar → Infinitivo** [pintando · pintar · escuchando · escuchado]

### 🟡 LEN.VER.NOPERS.G02 · LEN.VER.NOPERS · formasNoPersonales (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 2 ítems idénticos en otra plantilla (LEN.VER.NOPERS.G01, LEN.VER.NOPERS.G05)  
  Ejemplo: ids: `LEN.VER.NOPERS.G01@d1#12`, `LEN.VER.NOPERS.G02@d1#199`

### 🟡 LEN.VER.NOPERS.G03 · LEN.VER.NOPERS · formasNoPersonales (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 73%, n2 64%, n3 62%, n4 14%, n5 18%, n6 12%; 337 ítems idénticos en otra plantilla (LEN.VER.NOPERS.G04)  
  Ejemplo: ids: `LEN.VER.NOPERS.G03@d3#113`, `LEN.VER.NOPERS.G04@d3#100`

### 🟡 LEN.VER.NOPERS.G04 · LEN.VER.NOPERS · formasNoPersonales (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 72%, n2 64%, n3 62%, n4 16%, n5 16%, n6 16%; 337 ítems idénticos en otra plantilla (LEN.VER.NOPERS.G03)  
  Ejemplo: ids: `LEN.VER.NOPERS.G03@d3#113`, `LEN.VER.NOPERS.G04@d3#100`

### 🟡 LEN.VER.NOPERS.G05 · LEN.VER.NOPERS · formasNoPersonales (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 1 ítems idénticos en otra plantilla (LEN.VER.NOPERS.G02)  
  Ejemplo: ids: `LEN.VER.NOPERS.G02@d1#97`, `LEN.VER.NOPERS.G05@d1#58`

### 🟡 MAT.PRO.SUCESOS.G02 · MAT.PRO.SUCESOS · sucesos (aprobado)

- 🟡 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.14 (29 esqueletos en 200 ítems; el más repetido sale 30 veces: «Se lanza un dado de seis caras. Clasifica P suceso en seguro, posible o imposible. ‖ clasificar ‖ Salir un N · Salir un »)  
  Ejemplo: `MAT.PRO.SUCESOS.G02@d1#10` «Se lanza un dado de seis caras. Clasifica cada suceso en seguro, posible o imposible.» → **Salir un 6 → Posible \| Salir un 7 → Imposible \| Salir un número mayor que 3 → Posible \| Salir un número menor que 7 → Seguro** [Salir un número menor que 7 · Salir un 6 · Salir un número mayor que 3 · Salir un 7]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 4 (5.45) al 5 (4.95) (la otra medida sí sube)  
  Ejemplo: `MAT.PRO.SUCESOS.G02@d5#0` «Se lanza un dado de seis caras. Clasifica cada suceso en seguro, posible o imposible.» → **Salir un 0 → Imposible \| Salir un número impar menor que 4 → Posible \| Salir un número menor que 7 → Seguro \| Salir un número par mayor que 2 → Posible** [Salir un 0 · Salir un número impar menor que 4 · Salir un número par mayor que 2 · Salir un número menor que 7]

### 🟡 MAT.ROM.ESCR.G01 · MAT.ROM.ESCR · romanos (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 2%, n2 0%, n3 0%, n4 0%, n5 0%, n6 0%; 9 ítems idénticos en otra plantilla (MAT.ROM.ESCR.G02)  
  Ejemplo: ids: `MAT.ROM.ESCR.G01@d1#9`, `MAT.ROM.ESCR.G02@d1#157`

### 🟡 MAT.ROM.ESCR.G02 · MAT.ROM.ESCR · romanos (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%, n5 0%, n6 1%; 9 ítems idénticos en otra plantilla (MAT.ROM.ESCR.G01)  
  Ejemplo: ids: `MAT.ROM.ESCR.G01@d1#9`, `MAT.ROM.ESCR.G02@d1#157`

### 🟡 MAT.ROM.LEER.G01 · MAT.ROM.LEER · romanos (aprobado)

- 🟡 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 6: 0.12 (24 esqueletos en 200 ítems; el más repetido sale 14 veces: «Escribe en cifras: MMCDXCIV ‖ numerico ‖ »)  
  Ejemplo: `MAT.ROM.LEER.G01@d6#3` «Escribe en cifras: MMCDXCIV» → **2494**
- 🟡 **E3 Pistas graduadas que no regalan la respuesta:** la última pista contiene la respuesta en 3 de 1200 ítems (0%); una sola pista (no hay gradación posible)  
  Ejemplo: `MAT.ROM.LEER.G01@d1#33` «Escribe en cifras: X» → **10** — pistas: «I = 1, V = 5, X = 10, L = 50, C = 100, D = 500 y M = 1000.»

### 🟡 MAT.ROM.LEER.G02 · MAT.ROM.LEER · romanos (aprobado)

- 🟡 **B2 Diversidad de esqueletos / cobertura del banco:** esqueletos distintos ÷ ítems; peor nivel 1: 0.20 (39 esqueletos en 200 ítems; el más repetido sale 11 veces: «¿P P es XVII? ‖ eleccion ‖ N · N · N · N»)  
  Ejemplo: `MAT.ROM.LEER.G02@d1#28` «¿Qué número es XVII?» → **17** [16 · 18 · 17 · 27]
- 🟡 **D Progresión de dificultad 1→6:** medida simple: baja del nivel 5 (7.83) al 6 (3.60); sin subida real del nivel 1 al 6 (la otra medida sí sube)  
  Ejemplo: `MAT.ROM.LEER.G02@d6#0` «¿Cuál de estos números romanos está mal escrito?» → **MCVL** [MMDCCXII · MMCCLXXX · MMCCLXI · MCVL]

### 🔴 estático:LEN.CLA.SUSTADJ · LEN.CLA.SUSTADJ · estatico (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%; 1 ítems idénticos en otra plantilla (estático:LEN.ORT.AGU, estático:LEN.ORT.DIA, estático:LEN.ORT.HIA)  
  Ejemplo: ids: `LEN.CLA.SUSTADJ.0002`, `LEN.ORT.AGU.0004`, `LEN.ORT.DIA.0004`, `LEN.ORT.HIA.0003`
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «feliz → Adjetivo | gato → Sustantivo | hermoso → Adjetivo | » es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.CLA.SUSTADJ.0001` «Arrastra cada palabra a su caja.» → **feliz → Adjetivo \| gato → Sustantivo \| hermoso → Adjetivo \| mesa → Sustantivo** [gato · mesa · hermoso · feliz]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `LEN.CLA.SUSTADJ.0002` «¿Verdadero o falso?» → **Falso** [Verdadero · Falso] — mensaje sin error: «Los adjetivos acompañan al sustantivo; las palabras en -mente son adverbios.»

### 🔴 estático:LEN.CLA.VERBO · LEN.CLA.VERBO · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «come lee» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `LEN.CLA.VERBO.0001` «Toca los verbos.» → **come lee** [Ana · come · y · Luis · lee · en]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `LEN.CLA.VERBO.0001` «Toca los verbos.» → **come lee** [Ana · come · y · Luis · lee · en] — mensaje sin error: ««Parque» es un sustantivo: nombra un lugar.»

### 🔴 estático:LEN.COM.GEN · LEN.COM.GEN · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Cuenta un hecho reciente de interés público → noticia | Expl» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.GEN.0001` «Une cada texto con su género.» → **Cuenta un hecho reciente de interés público → noticia \| Explica paso a paso cómo hacer algo → instrucciones \| Intenta convencer para comprar un producto → anunc** [Cuenta un hecho reciente de interés público · Explica paso a paso cómo hacer algo · Intenta convencer para comprar un producto · Se dirige a alguien con saludo y despedida · noticia · instrucciones]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.COM.GEN.0001` «Une cada texto con su género.» → **Cuenta un hecho reciente de interés público → noticia \| Explica paso a paso cómo hacer algo → instrucciones \| Intenta convencer para comprar un producto → anunc** [Cuenta un hecho reciente de interés público · Explica paso a paso cómo hacer algo · Intenta convencer para comprar un producto · Se dirige a alguien con saludo y despedida · noticia · instrucciones]

### 🔴 estático:LEN.COM.INFER · LEN.COM.INFER · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 2 ítems  
  Ejemplo: `LEN.COM.INFER.0002` «En el poema, «no hay camino, / sino estelas en la mar» quiere decir que…» → **lo vivido no deja un camino fijo que se pueda repetir** [lo vivido no deja un camino fijo que se pueda repetir · el mar es un lugar peligroso para los caminantes que viajan · solo quien navega conoce el verdadero camino de la vida · los caminos de tierra son mejores que las rutas del mar] — «el mar es un lugar peligroso para los caminantes que viajan»
- 🔴 **B3 Respuesta correcta repetida:** nivel 4: «lo vivido no deja un camino fijo que se pueda repetir» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.COM.INFER.0002` «En el poema, «no hay camino, / sino estelas en la mar» quiere decir que…» → **lo vivido no deja un camino fijo que se pueda repetir** [lo vivido no deja un camino fijo que se pueda repetir · el mar es un lugar peligroso para los caminantes que viajan · solo quien navega conoce el verdadero camino de la vida · los caminos de tierra son mejores que las rutas del mar]
- 🟡 **F3 Mensaje para cada opción:** 5 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.COM.INFER.0002` «En el poema, «no hay camino, / sino estelas en la mar» quiere decir que…» → **lo vivido no deja un camino fijo que se pueda repetir** [lo vivido no deja un camino fijo que se pueda repetir · el mar es un lugar peligroso para los caminantes que viajan · solo quien navega conoce el verdadero camino de la vida · los caminos de tierra son mejores que las rutas del mar] — «el mar es un lugar peligroso para los caminantes que viajan» sin mensaje

### 🔴 estático:LEN.COM.PROP · LEN.COM.PROP · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «Adecuación → el texto se ajusta a la situación y al receptor» es la correcta en el 100% de los ítems (límite 25%)  
  Ejemplo: `LEN.COM.PROP.0001` «Une cada propiedad con su definición.» → **Adecuación → el texto se ajusta a la situación y al receptor \| Coherencia → las ideas tienen sentido y giran en torno a un tema \| Cohesión → las partes están bi** [Coherencia · Cohesión · Adecuación · las ideas tienen sentido y giran en torno a un tema · las partes están bien enlazadas con conectores y referencias · el texto se ajusta a la situación y al receptor]

### 🔴 estático:LEN.COM.RESU · LEN.COM.RESU · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Las abejas viven en colmenas organizadas < Cada grupo (reina» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.RESU.0001` «Ordena las ideas del texto para resumirlo.» → **Las abejas viven en colmenas organizadas < Cada grupo (reina, obreras, zánganos) tiene una función < Polinizan las plantas al ir de flor en flor < Su desaparici** [Las abejas viven en colmenas organizadas · Cada grupo (reina, obreras, zánganos) tiene una función · Polinizan las plantas al ir de flor en flor · Su desaparición pondría en riesgo nuestros alimentos]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.COM.RESU.0002` «¿Idea principal o detalle secundario?» → **Las abejas polinizan las plantas → Idea principal \| Las obreras fabrican la cera → Detalle secundario \| Los zánganos fecundan a la reina → Detalle secundario \| ** [Las abejas polinizan las plantas · Viven en colmenas organizadas · Las obreras fabrican la cera · Los zánganos fecundan a la reina]

### 🔴 estático:LEN.COM.SITU · LEN.COM.SITU · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «Canal → medio físico por el que circula | Contexto → circuns» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.SITU.0001` «Une cada elemento con su definición.» → **Canal → medio físico por el que circula \| Contexto → circunstancias que rodean la comunicación \| Código → sistema de signos compartido \| Emisor → quien envía el** [Emisor · Receptor · Código · Canal · Contexto · quien envía el mensaje]

### 🔴 estático:LEN.COM.TEMA · LEN.COM.TEMA · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 4 ítems  
  Ejemplo: `LEN.COM.TEMA.0001` «¿Cuál es el tema del texto?» → **La importancia de las abejas para las plantas y los alimentos** [La importancia de las abejas para las plantas y los alimentos · La fabricación de la miel y de la cera dentro de la colmena · Las tareas que realizan la reina y los zánganos en la colmena · Los peligros de las picaduras de abeja para las personas] — «Las tareas que realizan la reina y los zánganos en la colmena»
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «La importancia de las abejas para las plantas y los alimento» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.COM.TEMA.0001` «¿Cuál es el tema del texto?» → **La importancia de las abejas para las plantas y los alimentos** [La importancia de las abejas para las plantas y los alimentos · La fabricación de la miel y de la cera dentro de la colmena · Las tareas que realizan la reina y los zánganos en la colmena · Los peligros de las picaduras de abeja para las personas]
- 🟡 **F3 Mensaje para cada opción:** 9 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.COM.TEMA.0001` «¿Cuál es el tema del texto?» → **La importancia de las abejas para las plantas y los alimentos** [La importancia de las abejas para las plantas y los alimentos · La fabricación de la miel y de la cera dentro de la colmena · Las tareas que realizan la reina y los zánganos en la colmena · Los peligros de las picaduras de abeja para las personas] — «Las tareas que realizan la reina y los zánganos en la colmena» sin mensaje

### 🔴 estático:LEN.COM.TIPO · LEN.COM.TIPO · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: ««Creo que en vacaciones no debería haber deberes.» → argumen» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `LEN.COM.TIPO.0001` «Une cada fragmento con su tipo de texto.» → **«Creo que en vacaciones no debería haber deberes.» → argumentativo \| «La casa era pequeña, blanca y con ventanas azules.» → descriptivo \| «Las abejas son insect** [«Las abejas son insectos sociales que viven en colmenas.» · «Creo que en vacaciones no debería haber deberes.» · «Lucía subió los escalones con la linterna en la mano.» · «La casa era pequeña, blanca y con ventanas azules.» · expositivo · argumentativo]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.COM.TIPO.0002` «¿Rasgo de texto narrativo o descriptivo?» → **Abundancia de adjetivos → Descriptivo \| Enumeración de rasgos → Descriptivo \| Narrador y personajes → Narrativo \| Sucesión de acciones en el tiempo → Narrativo ** [Sucesión de acciones en el tiempo · Verbos de acción en pasado · Narrador y personajes · Abundancia de adjetivos · Enumeración de rasgos · Verbos de estado (ser, estar, tener)]

### 🔴 estático:LEN.LEX.CAMPO · LEN.LEX.CAMPO · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 3 ítems  
  Ejemplo: `LEN.LEX.CAMPO.0001` ««Martillo, sierra, destornillador, alicates» forman el campo semántico de…» → **las herramientas** [las herramientas · los oficios · los metales] — «los oficios»
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «las herramientas» es la correcta en el 100% de los ítems (límite 50%)  
  Ejemplo: `LEN.LEX.CAMPO.0001` ««Martillo, sierra, destornillador, alicates» forman el campo semántico de…» → **las herramientas** [las herramientas · los oficios · los metales]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.CAMPO.0003` «¿Qué palabra no pertenece al campo semántico de los instrumentos musicales?» → **pentagrama** [violín · flauta · pentagrama · tambor]
- 🟡 **F3 Mensaje para cada opción:** 7 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.LEX.CAMPO.0001` ««Martillo, sierra, destornillador, alicates» forman el campo semántico de…» → **las herramientas** [las herramientas · los oficios · los metales] — «los oficios» sin mensaje

### 🔴 estático:LEN.LEX.CTX · LEN.LEX.CTX · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 3 ítems  
  Ejemplo: `LEN.LEX.CTX.0001` ««Tras la tormenta, el río se desbordó e inundó los campos». «Desbordó» significa…» → **salió de su cauce** [salió de su cauce · se secó · cambió de color] — «se secó»
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «salió de su cauce» es la correcta en el 100% de los ítems (límite 50%)  
  Ejemplo: `LEN.LEX.CTX.0001` ««Tras la tormenta, el río se desbordó e inundó los campos». «Desbordó» significa…» → **salió de su cauce** [salió de su cauce · se secó · cambió de color]
- 🟡 **E5 Explicación de cada error remite a su error típico:** ningún mensaje por error típico (elección o numérico: debería tenerlos)  
  Ejemplo: `LEN.LEX.CTX.0001` ««Tras la tormenta, el río se desbordó e inundó los campos». «Desbordó» significa…» → **salió de su cauce** [salió de su cauce · se secó · cambió de color]
- 🟡 **F3 Mensaje para cada opción:** 6 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.LEX.CTX.0001` ««Tras la tormenta, el río se desbordó e inundó los campos». «Desbordó» significa…» → **salió de su cauce** [salió de su cauce · se secó · cambió de color] — «se secó» sin mensaje

### 🔴 estático:LEN.LEX.DEN · LEN.LEX.DEN · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 1 ítems  
  Ejemplo: `LEN.LEX.DEN.0001` «En «Ese chico es un lince», la palabra «lince» se usa con sentido…» → **connotativo: 'muy listo'** [connotativo: 'muy listo' · denotativo: el animal] — «denotativo: el animal»
- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «connotativo: 'muy listo'» es la correcta en el 100% de los ítems (límite 75%)  
  Ejemplo: `LEN.LEX.DEN.0001` «En «Ese chico es un lince», la palabra «lince» se usa con sentido…» → **connotativo: 'muy listo'** [connotativo: 'muy listo' · denotativo: el animal]
- 🟡 **E5 Explicación de cada error remite a su error típico:** ningún mensaje por error típico (elección o numérico: debería tenerlos)  
  Ejemplo: `LEN.LEX.DEN.0001` «En «Ese chico es un lince», la palabra «lince» se usa con sentido…» → **connotativo: 'muy listo'** [connotativo: 'muy listo' · denotativo: el animal]
- 🟡 **F3 Mensaje para cada opción:** 1 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.LEX.DEN.0001` «En «Ese chico es un lince», la palabra «lince» se usa con sentido…» → **connotativo: 'muy listo'** [connotativo: 'muy listo' · denotativo: el animal] — «denotativo: el animal» sin mensaje

### 🔴 estático:LEN.LEX.DICC · LEN.LEX.DICC · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 1 ítems  
  Ejemplo: `LEN.LEX.DICC.0002` «Para buscar «cantábamos» en el diccionario, buscas…» → **cantar** [cantar · cantábamos · canto] — «cantábamos»
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «caballo < cabeza < cable < cabra» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.LEX.DICC.0001` «Ordena como en el diccionario.» → **caballo < cabeza < cable < cabra** [caballo · cabeza · cable · cabra]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.DICC.0003` «Une cada abreviatura con su significado.» → **adj. → adjetivo \| adv. → adverbio \| f. → femenino \| m. → masculino \| tr. → verbo transitivo** [m. · f. · adj. · tr. · adv. · masculino]
- 🟡 **F3 Mensaje para cada opción:** 1 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.LEX.DICC.0002` «Para buscar «cantábamos» en el diccionario, buscas…» → **cantar** [cantar · cantábamos · canto] — «cantábamos» sin mensaje

### 🔴 estático:LEN.LEX.FRAS · LEN.LEX.FRAS · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Costar un ojo de la cara → ser muy caro | Estar en las nubes» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `LEN.LEX.FRAS.0001` «Une cada frase hecha con su significado.» → **Costar un ojo de la cara → ser muy caro \| Estar en las nubes → estar distraído \| Meter la pata → equivocarse \| Tomar el pelo → burlarse de alguien** [Estar en las nubes · Meter la pata · Tomar el pelo · Costar un ojo de la cara · estar distraído · equivocarse]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.FRAS.0001` «Une cada frase hecha con su significado.» → **Costar un ojo de la cara → ser muy caro \| Estar en las nubes → estar distraído \| Meter la pata → equivocarse \| Tomar el pelo → burlarse de alguien** [Estar en las nubes · Meter la pata · Tomar el pelo · Costar un ojo de la cara · estar distraído · equivocarse]

### 🔴 estático:LEN.LEX.POLI · LEN.LEX.POLI · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 2 ítems  
  Ejemplo: `LEN.LEX.POLI.0001` ««Banco» puede ser un asiento o una entidad financiera. Es una palabra…» → **polisémica** [polisémica · sinónima · antónima] — «sinónima»
- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%; 1 ítems idénticos en otra plantilla (estático:LEN.ORT.HIA, estático:MAT.GEO.TRIANG, estático:MAT.OPE.EQUIV)  
  Ejemplo: ids: `LEN.LEX.POLI.0003`, `LEN.ORT.HIA.0005`, `MAT.GEO.TRIANG.0001`, `MAT.OPE.EQUIV.0001`
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «polisémica» es la correcta en el 100% de los ítems (límite 50%)  
  Ejemplo: `LEN.LEX.POLI.0001` ««Banco» puede ser un asiento o una entidad financiera. Es una palabra…» → **polisémica** [polisémica · sinónima · antónima]
- 🟡 **F3 Mensaje para cada opción:** 3 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.LEX.POLI.0001` ««Banco» puede ser un asiento o una entidad financiera. Es una palabra…» → **polisémica** [polisémica · sinónima · antónima] — «sinónima» sin mensaje

### 🔴 estático:LEN.LEX.REG · LEN.LEX.REG · estatico (aprobado)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «e-mail → correo electrónico | feedback → retroalimentación |» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.LEX.REG.0001` «Une cada extranjerismo con su equivalente en español.» → **e-mail → correo electrónico \| feedback → retroalimentación \| parking → aparcamiento \| show → espectáculo** [e-mail · parking · show · feedback · correo electrónico · aparcamiento]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.REG.0001` «Une cada extranjerismo con su equivalente en español.» → **e-mail → correo electrónico \| feedback → retroalimentación \| parking → aparcamiento \| show → espectáculo** [e-mail · parking · show · feedback · correo electrónico · aparcamiento]

### 🔴 estático:LEN.LEX.SIN · LEN.LEX.SIN · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 3 ítems  
  Ejemplo: `LEN.LEX.SIN.0003` «En «El agua de la fuente está muy clara», ¿qué palabra puede sustituir a «clara»?» → **transparente** [transparente · evidente · luminosa] — «luminosa»
- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «perenne» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.LEX.SIN.0006` «¿Qué palabra NO es sinónimo de las demás?» → **perenne** [efímero · fugaz · pasajero · perenne]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.SIN.0004` «¿El antónimo se forma con prefijo o es otra palabra?» → **comprar / vender → Otra palabra \| frío / calor → Otra palabra \| hacer / deshacer → Con prefijo \| legal / ilegal → Con prefijo \| posible / imposible → Con prefij** [posible / imposible · legal / ilegal · hacer / deshacer · subir / bajar · frío / calor · comprar / vender]
- 🟡 **F3 Mensaje para cada opción:** 5 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.LEX.SIN.0003` «En «El agua de la fuente está muy clara», ¿qué palabra puede sustituir a «clara»?» → **transparente** [transparente · evidente · luminosa] — «luminosa» sin mensaje

### 🔴 estático:LEN.LEX.SINON · LEN.LEX.SINON · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «alegre → contento | comenzar → empezar | rápido → veloz» es la correcta en el 100% de los ítems (límite 25%)  
  Ejemplo: `LEN.LEX.SINON.0001` «Une cada palabra con su sinónimo.» → **alegre → contento \| comenzar → empezar \| rápido → veloz** [rápido · alegre · comenzar · empezar · veloz · contento]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LEX.SINON.0001` «Une cada palabra con su sinónimo.» → **alegre → contento \| comenzar → empezar \| rápido → veloz** [rápido · alegre · comenzar · empezar · veloz · contento]

### 🔴 estático:LEN.LIT.AUTOBRA · LEN.LIT.AUTOBRA · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «Federico García Lorca → Bodas de sangre | Gustavo Adolfo Béc» es la correcta en el 100% de los ítems (límite 25%)  
  Ejemplo: `LEN.LIT.AUTOBRA.0001` «Une cada autor con su obra.» → **Federico García Lorca → Bodas de sangre \| Gustavo Adolfo Bécquer → Rimas \| Miguel de Cervantes → Don Quijote de la Mancha** [Miguel de Cervantes · Federico García Lorca · Gustavo Adolfo Bécquer · Rimas · Don Quijote de la Mancha · Bodas de sangre]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.LIT.AUTOBRA.0001` «Une cada autor con su obra.» → **Federico García Lorca → Bodas de sangre \| Gustavo Adolfo Bécquer → Rimas \| Miguel de Cervantes → Don Quijote de la Mancha** [Miguel de Cervantes · Federico García Lorca · Gustavo Adolfo Bécquer · Rimas · Don Quijote de la Mancha · Bodas de sangre]

### 🔴 estático:LEN.LIT.CRONO · LEN.LIT.CRONO · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Gonzalo de Berceo < Garcilaso de la Vega < Gustavo Adolfo Bé» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `LEN.LIT.CRONO.0001` «Ordena a estos autores del más antiguo al más reciente.» → **Gonzalo de Berceo < Garcilaso de la Vega < Gustavo Adolfo Bécquer < Federico García Lorca** [Gustavo Adolfo Bécquer · Gonzalo de Berceo · Federico García Lorca · Garcilaso de la Vega]

### 🔴 estático:LEN.ORT.AGU · LEN.ORT.AGU · estatico (aprobado)

- 🟡 **A3 Distractores con error típico:** distractor sin error típico: 1 ítems  
  Ejemplo: `LEN.ORT.AGU.0001` «¿Qué tipo de palabra es «canción»?» → **Aguda** [Aguda · Llana · Esdrújula] — «Esdrújula»
- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%; 11 ítems idénticos en otra plantilla (LEN.ORT.AGU.G01, LEN.ORT.AGU.G02, LEN.ORT.AGU.G01, LEN.ORT.AGU.G02, estático:LEN.CLA.SUSTADJ, estático:LEN.ORT.DIA, estático:LEN.ORT.HIA)  
  Ejemplo: ids: `LEN.ORT.AGU.G01@d1#166`, `LEN.ORT.AGU.G02@d1#106`, `LEN.ORT.AGU.0015`
- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «es aguda terminada en -s precedida de otra consonante» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.AGU.0007` ««Robots» no lleva tilde porque…» → **es aguda terminada en -s precedida de otra consonante** [es aguda terminada en -s precedida de otra consonante · es una palabra llana · es un monosílabo]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `LEN.ORT.AGU.0014` «¿Dónde va la tilde? Si no lleva, pulsa «Sin tilde».» → **café**
- 🟡 **F3 Mensaje para cada opción:** 1 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.ORT.AGU.0001` «¿Qué tipo de palabra es «canción»?» → **Aguda** [Aguda · Llana · Esdrújula] — «Esdrújula» sin mensaje

### 🔴 estático:LEN.ORT.DIA · LEN.ORT.DIA · estatico (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%, n4 0%; 1 ítems idénticos en otra plantilla (estático:LEN.CLA.SUSTADJ, estático:LEN.ORT.AGU, estático:LEN.ORT.HIA)  
  Ejemplo: ids: `LEN.CLA.SUSTADJ.0002`, `LEN.ORT.AGU.0004`, `LEN.ORT.DIA.0004`, `LEN.ORT.HIA.0003`
- 🔴 **B3 Respuesta correcta repetida:** nivel 4: «En «Dámelo a mí», «mí» lleva tilde porque es pronombre perso» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.DIA.0008` «Completa la justificación con las piezas.» → **En «Dámelo a mí», «mí» lleva tilde porque es pronombre personal; «mi», sin tilde, es determinante posesivo.** [pronombre personal · determinante posesivo · adverbio · artículo]

### 🔴 estático:LEN.ORT.HIA · LEN.ORT.HIA · estatico (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%, n3 0%; 2 ítems idénticos en otra plantilla (estático:LEN.CLA.SUSTADJ, estático:LEN.ORT.AGU, estático:LEN.ORT.DIA, estático:LEN.LEX.POLI, estático:MAT.GEO.TRIANG, estático:MAT.OPE.EQUIV)  
  Ejemplo: ids: `LEN.CLA.SUSTADJ.0002`, `LEN.ORT.AGU.0004`, `LEN.ORT.DIA.0004`, `LEN.ORT.HIA.0003`
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «un hiato» es la correcta en el 100% de los ítems (límite 75%)  
  Ejemplo: `LEN.ORT.HIA.0001` «En «río», las vocales «í-o» forman…» → **un hiato** [un hiato · un diptongo]

### 🔴 estático:LEN.ORT.HOM · LEN.ORT.HOM · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 2 ítems  
  Ejemplo: `LEN.ORT.HOM.0002` «Completa: «¡___, me he pillado el dedo!».» → **Ay** [Ay · Hay · Ahí] — «Ahí»
- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «tubo ai» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.HOM.0007` «Toca las palabras mal escritas.» → **tubo ai** [Ayer · tubo · fiebre · y · hoy · no]
- 🟡 **F3 Mensaje para cada opción:** 2 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.ORT.HOM.0002` «Completa: «¡___, me he pillado el dedo!».» → **Ay** [Ay · Hay · Ahí] — «Ahí» sin mensaje

### 🔴 estático:LEN.ORT.PQ · LEN.ORT.PQ · estatico (aprobado)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 5 ítems  
  Ejemplo: `LEN.ORT.PQ.0001` «Completa: «¿___ no viniste ayer?».» → **Por qué** [Por qué · Porque · Porqué] — «Porqué»
- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «por que» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.ORT.PQ.0005` «Completa: «Esa es la razón ___ lo hizo».» → **por que** [por que · porque · porqué · por qué]
- 🟡 **F3 Mensaje para cada opción:** 6 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.ORT.PQ.0001` «Completa: «¿___ no viniste ayer?».» → **Por qué** [Por qué · Porque · Porqué] — «Porqué» sin mensaje

### 🔴 estático:LEN.REC.FIGURAS · LEN.REC.FIGURAS · estatico (borrador)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 1 ítems  
  Ejemplo: `LEN.REC.FIGURAS.0001` «¿Qué figura hay en «Tus ojos son dos luceros»?» → **Metáfora** [Metáfora · Símil o comparación · Hipérbole] — «Símil o comparación»
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Metáfora» es la correcta en el 100% de los ítems (límite 50%)  
  Ejemplo: `LEN.REC.FIGURAS.0001` «¿Qué figura hay en «Tus ojos son dos luceros»?» → **Metáfora** [Metáfora · Símil o comparación · Hipérbole]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `LEN.REC.FIGURAS.0001` «¿Qué figura hay en «Tus ojos son dos luceros»?» → **Metáfora** [Metáfora · Símil o comparación · Hipérbole] — mensaje sin error: «Para que sea símil hace falta un nexo comparativo: «tus ojos son como luceros».»
- 🟡 **F3 Mensaje para cada opción:** 1 opciones o explicaciones sin mensaje  
  Ejemplo: `LEN.REC.FIGURAS.0001` «¿Qué figura hay en «Tus ojos son dos luceros»?» → **Metáfora** [Metáfora · Símil o comparación · Hipérbole] — «Hipérbole» sin mensaje

### 🔴 estático:LEN.SIN.COMPL · LEN.SIN.COMPL · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «Predicado: Vive…Ana. | Núcleo verbal: Vive…Vive | CC de luga» es la correcta en el 100% de los ítems (límite 25%)  
  Ejemplo: `LEN.SIN.COMPL.0001` «Analiza la oración capa a capa: verbo, sujeto (¿está omitido?), predicado y funciones.» → **Predicado: Vive…Ana. \| Núcleo verbal: Vive…Vive \| CC de lugar: en…Ana. \| Compl. del nombre: de…Ana.** [Vive · en · la · casa · de · Ana.]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 6 mensajes de error llevan su error típico  
  Ejemplo: `LEN.SIN.COMPL.0001` «Analiza la oración capa a capa: verbo, sujeto (¿está omitido?), predicado y funciones.» → **Predicado: Vive…Ana. \| Núcleo verbal: Vive…Vive \| CC de lugar: en…Ana. \| Compl. del nombre: de…Ana.** [Vive · en · la · casa · de · Ana.] — mensaje sin error: «El verbo es la palabra que cambia si cuentas lo mismo ayer o mañana: expresa la acción o el estado.»

### 🔴 estático:LEN.SIN.SUJPRED · LEN.SIN.SUJPRED · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «Sujeto: El…gato | Predicado verbal: duerme.…duerme. | Núcleo» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.SIN.SUJPRED.0001` «Analiza la oración capa a capa: verbo, sujeto y predicado.» → **Sujeto: El…gato \| Predicado verbal: duerme.…duerme. \| Núcleo verbal: duerme.…duerme.** [El · gato · duerme.]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 10 mensajes de error llevan su error típico  
  Ejemplo: `LEN.SIN.SUJPRED.0001` «Analiza la oración capa a capa: verbo, sujeto y predicado.» → **Sujeto: El…gato \| Predicado verbal: duerme.…duerme. \| Núcleo verbal: duerme.…duerme.** [El · gato · duerme.] — mensaje sin error: «El verbo es la palabra que cambia si cuentas lo mismo ayer o mañana: expresa la acción o el estado.»

### 🔴 estático:LEN.VER.ANALISIS · LEN.VER.ANALISIS · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Persona: primera | Número: plural | Tiempo: pretérito imperf» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `LEN.VER.ANALISIS.0001` «Analiza la forma verbal «cantábamos».» → **Persona: primera \| Número: plural \| Tiempo: pretérito imperfecto \| Modo: indicativo** [primera · segunda · tercera · singular · plural · presente]

### 🔴 estático:MAT.DIV.MCD · MAT.DIV.MCD · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 3: «El m.c.d. de 12 y 18 es 6 porque es el mayor de sus divisore» es la correcta en el 100% de los ítems (límite 30%)  
  Ejemplo: `MAT.DIV.MCD.0001` «Completa la justificación.» → **El m.c.d. de 12 y 18 es 6 porque es el mayor de sus divisores comunes.** [6 · 3 · 36 · mayor · menor]

### 🔴 estático:MAT.GEO.AREA · MAT.GEO.AREA · estatico (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n4 0%; 1 ítems idénticos en otra plantilla (MAT.GEO.AREA.G01, MAT.GEO.AREA.G02, MAT.GEO.AREA.G03, MAT.GEO.AREA.G04, MAT.GEO.AREA.G05, MAT.GEO.AREA.G06)  
  Ejemplo: ids: `MAT.GEO.AREA.G01@d2#195`, `MAT.GEO.AREA.G02@d2#199`, `MAT.GEO.AREA.G03@d2#187`, `MAT.GEO.AREA.G04@d2#195`, `MAT.GEO.AREA.G05@d2#197`, `MAT.GEO.AREA.G06@d2#175`, `MAT.GEO.AREA.0001`
- 🔴 **B3 Respuesta correcta repetida:** nivel 4: «8.» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `MAT.GEO.AREA.0001` «Un marco de fotos tiene esta forma: la parte blanca es el hueco. Calcula el área del marco.» → **8.**

### 🔴 estático:MAT.GEO.TRIANG · MAT.GEO.TRIANG · estatico (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%; 1 ítems idénticos en otra plantilla (estático:LEN.LEX.POLI, estático:LEN.ORT.HIA, estático:MAT.OPE.EQUIV)  
  Ejemplo: ids: `LEN.LEX.POLI.0003`, `LEN.ORT.HIA.0005`, `MAT.GEO.TRIANG.0001`, `MAT.OPE.EQUIV.0001`
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Lados 3, 4 y 5 → Escaleno | Lados 4, 4 y 6 → Isósceles | Lad» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `MAT.GEO.TRIANG.0002` «Clasifica cada triángulo según sus lados.» → **Lados 3, 4 y 5 → Escaleno \| Lados 4, 4 y 6 → Isósceles \| Lados 5, 5 y 5 → Equilátero \| Lados 7, 7 y 7 → Equilátero** [Lados 5, 5 y 5 · Lados 4, 4 y 6 · Lados 3, 4 y 5 · Lados 7, 7 y 7]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `MAT.GEO.TRIANG.0001` «¿Verdadero o falso?» → **Verdadero** [Verdadero · Falso] — mensaje sin error: «Es verdadero: da igual la forma del triángulo, sus ángulos suman 180°.»

### 🔴 estático:MAT.NUM.FRAEQ · MAT.NUM.FRAEQ · estatico (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n2 0%, n3 0%; 1 ítems idénticos en otra plantilla (estático:MAT.NUM.FRAREP)  
  Ejemplo: ids: `MAT.NUM.FRAEQ.0003`, `MAT.NUM.FRAREP.0001`
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «1/2» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `MAT.NUM.FRAEQ.0001` «Colorea la mitad de la barra.» → **1/2**

### 🔴 estático:MAT.NUM.FRAREP · MAT.NUM.FRAREP · estatico (aprobado)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%; 3 ítems idénticos en otra plantilla (MAT.NUM.FRAREP.G01, estático:MAT.NUM.FRAEQ)  
  Ejemplo: ids: `MAT.NUM.FRAREP.G01@d5#184`, `MAT.NUM.FRAREP.0003`
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «3/4» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `MAT.NUM.FRAREP.0001` «Colorea 3/4 de la barra.» → **3/4**

### 🔴 estático:MAT.OPE.EQUIV · MAT.OPE.EQUIV · estatico (borrador)

- 🟡 **B1 Duplicados exactos:** duplicados exactos dentro de la plantilla (por nivel): n1 0%, n2 0%; 1 ítems idénticos en otra plantilla (estático:LEN.LEX.POLI, estático:LEN.ORT.HIA, estático:MAT.GEO.TRIANG)  
  Ejemplo: ids: `LEN.LEX.POLI.0003`, `LEN.ORT.HIA.0005`, `MAT.GEO.TRIANG.0001`, `MAT.OPE.EQUIV.0001`
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «1/4 < 0,5 < 2/3 < 0,75» es la correcta en el 100% de los ítems (límite 38%)  
  Ejemplo: `MAT.OPE.EQUIV.0002` «Ordena de menor a mayor.» → **1/4 < 0,5 < 2/3 < 0,75** [0,5 · 1/4 · 0,75 · 2/3]

### 🔴 estático:MAT.OPE.FRACSUM · MAT.OPE.FRACSUM · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «3/4» es la correcta en el 100% de los ítems (límite 15%)  
  Ejemplo: `MAT.OPE.FRACSUM.0001` «Calcula 1/2 + 1/4 y escribe el resultado como fracción irreducible.» → **3/4**
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `MAT.OPE.FRACSUM.0001` «Calcula 1/2 + 1/4 y escribe el resultado como fracción irreducible.» → **3/4** — mensaje sin error: «No se suman los denominadores: primero se reduce a común denominador.»

### 🔴 estático:MAT.OPE.JERARQ · MAT.OPE.JERARQ · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «Resolver el paréntesis: 5 − 2 = 3 < Multiplicar: 4 × 3 = 12 » es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `MAT.OPE.JERARQ.0001` «Ordena los pasos para calcular 3 + 4 × (5 − 2).» → **Resolver el paréntesis: 5 − 2 = 3 < Multiplicar: 4 × 3 = 12 < Sumar: 3 + 12 = 15** [Sumar: 3 + 12 = 15 · Resolver el paréntesis: 5 − 2 = 3 · Multiplicar: 4 × 3 = 12]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `MAT.OPE.JERARQ.0002` «Calcula 3 + 4 × (5 − 2).» → **15** — mensaje sin error: «Has sumado antes de multiplicar: la multiplicación va antes que la suma.»
- 🟡 **F1 Tiempo estimado por ítem:** p90 93 s; 1 de 2 ítems pasan de 90 s  
  Ejemplo: `MAT.OPE.JERARQ.0001` «Ordena los pasos para calcular 3 + 4 × (5 − 2).» → **Resolver el paréntesis: 5 − 2 = 3 < Multiplicar: 4 × 3 = 12 < Sumar: 3 + 12 = 15** [Sumar: 3 + 12 = 15 · Resolver el paréntesis: 5 − 2 = 3 · Multiplicar: 4 × 3 = 12]

### 🔴 estático:MAT.POR.PORCENT · MAT.POR.PORCENT · estatico (borrador)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 1 ítems  
  Ejemplo: `MAT.POR.PORCENT.0001` «¿Cuánto es el 25 % de 80?» → **20** [20 · 25 · 32] — «25»
- 🔴 **B3 Respuesta correcta repetida:** nivel 2: «20» es la correcta en el 50% de los ítems (límite 15%)  
  Ejemplo: `MAT.POR.PORCENT.0001` «¿Cuánto es el 25 % de 80?» → **20** [20 · 25 · 32]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 2 mensajes de error llevan su error típico  
  Ejemplo: `MAT.POR.PORCENT.0001` «¿Cuánto es el 25 % de 80?» → **20** [20 · 25 · 32] — mensaje sin error: «El 25 % no es 25 unidades: es 25 de cada 100, la cuarta parte.»
- 🟡 **F3 Mensaje para cada opción:** 1 opciones o explicaciones sin mensaje  
  Ejemplo: `MAT.POR.PORCENT.0001` «¿Cuánto es el 25 % de 80?» → **20** [20 · 25 · 32] — «32» sin mensaje

### 🔴 estático:MAT.ROM.LECTURA · MAT.ROM.LECTURA · estatico (borrador)

- 🔴 **A3 Distractores con error típico:** distractor sin error típico: 1 ítems  
  Ejemplo: `MAT.ROM.LECTURA.0001` «¿Qué número es XIV?» → **14** [14 · 16 · 114] — «16»
- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «14» es la correcta en el 100% de los ítems (límite 50%)  
  Ejemplo: `MAT.ROM.LECTURA.0001` «¿Qué número es XIV?» → **14** [14 · 16 · 114]
- 🔴 **E5 Explicación de cada error remite a su error típico:** 0 de 1 mensajes de error llevan su error típico  
  Ejemplo: `MAT.ROM.LECTURA.0001` «¿Qué número es XIV?» → **14** [14 · 16 · 114] — mensaje sin error: «Has leído XVI. En XIV la I va delante de la V y resta: 10 + 4 = 14.»
- 🟡 **F3 Mensaje para cada opción:** 1 opciones o explicaciones sin mensaje  
  Ejemplo: `MAT.ROM.LECTURA.0001` «¿Qué número es XIV?» → **14** [14 · 16 · 114] — «114» sin mensaje

### 🔴 estático:MAT.UNI.LONG · MAT.UNI.LONG · estatico (borrador)

- 🔴 **B3 Respuesta correcta repetida:** nivel 1: «1 cm → 10 mm | 1 km → 1000 m | 1 m → 100 cm» es la correcta en el 100% de los ítems (límite 25%)  
  Ejemplo: `MAT.UNI.LONG.0001` «Une cada medida con su equivalencia.» → **1 cm → 10 mm \| 1 km → 1000 m \| 1 m → 100 cm** [1 km · 1 m · 1 cm · 10 mm · 1000 m · 100 cm]
- 🟡 **E6 Contrato de intento:** 1 ítems de peldaño 1–2 sin pista ni mensaje para el reintento  
  Ejemplo: `MAT.UNI.LONG.0001` «Une cada medida con su equivalencia.» → **1 cm → 10 mm \| 1 km → 1000 m \| 1 m → 100 cm** [1 km · 1 m · 1 cm · 10 mm · 1000 m · 100 cm]

