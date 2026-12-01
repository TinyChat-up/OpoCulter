# Diferencias entre los enunciados oficiales y los de la app

Norma (encargo SINMAC §2): los enunciados de los exámenes oficiales del Modo Tribunal son **literales** al PDF. Solo se admiten cuatro tipos de diferencia, que no se tocan:

- **forma:** maquetación, saltos de línea, viñetas, numeración (tablas copiadas en línea con «/», «|», «;» o «:», letras de apartado, cabeceras de las tablas de respuesta que se omiten);
- **tipografía equivalente:** comillas, guiones, símbolos y unidades con el mismo valor (superíndices, «×», «°»);
- **figura:** sustituida por la imagen o su descripción entre corchetes;
- **texto protegido:** sustituido por un enlace (la remisión «Consultar el cuadernillo oficial»).

Cualquier otra diferencia (palabra cambiada, añadida o quitada, número, puntuación que cambia el sentido o resumen) se corrige en los datos. Lo comprueba `tools/legal/comprobar_oficiales.py`, que falla si aparece una diferencia que no esté en `tools/legal/diferencias.json` con un tipo admitido. Esta tabla se genera desde ese archivo (`--registrar`); no se edita a mano.

**Referencia:** `docs/examenes/texto/*.txt` (capa de texto del PDF o, en los cuadernillos de 2026, OCR), sin tocar. Las erratas del OCR que se corrigen antes de comparar están en la sección final y se han verificado en la imagen de la página del PDF oficial.

**Resumen:** 46 diferencias en 44 preguntas de 139: 35 de forma, 5 de figura, 3 de texto protegido, 3 de tipografía equivalente.

**Relación con el registro anterior:** el cotejo de la fase 07 (`scripts/comprobar_derechos.py`, CORRECCIONES_OCR.md §7) daba 45 enunciados no literales, más 6 diferencias de maquetación anotadas aparte (51 en total). Este comprobador compara por palabras y signos (no por caracteres) y separa los tipos: quedan 44 enunciados no literales con 46 diferencias admitidas; 7 diferencias que no eran de un tipo admitido se han corregido en los datos (sección «Diferencias corregidas»), y 4 erratas del OCR del texto de referencia se corrigen antes de comparar (2026 O L6 deja así de contar como no literal).

| Id | Examen | Pregunta | Tipo | Texto oficial (fragmento) | Texto de la app (fragmento) | Nota |
|---|---|---|---|---|---|---|
| DIF-001 | 2019_aplazada | L2 | texto protegido | — | [Cita del texto base protegido: consúltese en el PDF oficial] | Cita sustituida por la remisión al cuadernillo oficial |
| DIF-002 | 2019_aplazada | L5 | forma | — | / | Separadores de la tabla o de la lista copiada en línea |
| DIF-003 | 2019_aplazada | L7 | forma | — | / ⟨…⟩ / | Separadores de la tabla o de la lista copiada en línea |
| DIF-004 | 2019_aplazada | M6 | forma | 3 / 10 ⟨…⟩ 10 / 10 ⟨…⟩ 5 / 10 | · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ 3 / 10 · 10 / 10 · 5 / 10 · | Columnas de «relacione con flechas» copiadas como dos listas separadas por «·» |
| DIF-005 | 2019_aplazada | M8 | forma | — | : ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ : ⟨…⟩ . | Separadores de la tabla o de la lista copiada en línea |
| DIF-006 | 2019_ordinaria | L3 | texto protegido | los precios , los catálogos , el azul del océano en los | [Cita del texto base protegido: consúltese en el PDF oficial] ⟨…⟩ [Cita del texto base protegido: consúltese en el PDF oficial] ⟨…⟩ Enumeración . Meto… | Los versos citados se sustituyen por la remisión; las opciones, literales y en su orden |
| DIF-007 | 2019_ordinaria | L5 | texto protegido | — | [Cita del texto base protegido: consúltese en el PDF oficial] | Cita sustituida por la remisión al cuadernillo oficial |
| DIF-008 | 2019_ordinaria | L7 | forma | — | / ⟨…⟩ / | Separadores de la tabla o de la lista copiada en línea |
| DIF-009 | 2019_ordinaria | M1 | figura | b c d ⟨…⟩ . Exprese las siguientes cantidades en lo que se indica : a 10h ⟨…⟩ ' ⟨…⟩ segundos ⟨…⟩ 170 ' 600 ' ' = horas c 110 ' 300 ' ' = minutos ⟨…⟩ .… | ) 4 / 5 + ⟨…⟩ / ⟨…⟩ + 2 / 15 − 2 / 5 ⟨…⟩ ) ⟨…⟩ / 4 + 2 / 6 − 3 / 12 ⟨…⟩ c ) 4 / 9 + 2 / 6 − 2 / 5 ⟨…⟩ d ) 2 / 6 + 6 / 12 + 7 / 6 − 2 / 3 = | Operaciones con fracciones en imagen, transcritas (imagen de la pág. 7) |
| DIF-010 | 2019_ordinaria | M2 | forma | — | ) ⟨…⟩ ) ⟨…⟩ ) | Separadores de la tabla o de la lista copiada en línea |
| DIF-011 | 2019_ordinaria | M6 | forma | — | Resultados : Grupo 1 : 6 ; Grupo 2 : 4 ; Grupo 3 : 7 ; Grupo 4 : 9 ; Grupo 5 : 9 . | Tabla «Resultados» en línea; cabecera de la tabla de respuesta omitida |
| DIF-012 | 2019_ordinaria | M7 | forma | Juan María Luisa Roberto 8 | ( ⟨…⟩ \| ⟨…⟩ \| ⟨…⟩ \| ⟨…⟩ ) | Tabla de respuesta en línea; sus filas (los nombres) ya están en el enunciado |
| DIF-013 | 2022_ordinaria | L5 | forma | — | / | Separadores de la tabla o de la lista copiada en línea |
| DIF-014 | 2022_ordinaria | L9 | forma | . a ) c ) a . 2 ) Ojalá se de cuenta ⟨…⟩ b . 1 ) ¿ Confías en mí ? ⟨…⟩ b ) d ) b . 2 ) ¿ Confías en mi ? | a . 2 ) Ojalá se de cuenta . b . 1 ) ¿ Confías en mí ? b . 2 ) ¿ Confías en mi ? ⟨…⟩ ) Sé paciente y espera tu turno . | Opciones maquetadas a dos columnas, copiadas en orden |
| DIF-015 | 2022_ordinaria | M3 | forma | — | ) ⟨…⟩ ) | Separadores de la tabla o de la lista copiada en línea |
| DIF-016 | 2022_ordinaria | M4 | forma | — | ) ⟨…⟩ ) ⟨…⟩ ) | Separadores de la tabla o de la lista copiada en línea |
| DIF-017 | 2022_ordinaria | M5 | figura | — | [Figura: fachada formada por un rectángulo de 12 m de base y 8,5 m de altura; encima, un rectángulo de 4 m de ancho y 3 m de alto rematado por un triá… | Figura descrita entre corchetes |
| DIF-018 | 2022_ordinaria | M7 | forma | TEMPERATURA ( º C ⟨…⟩ FRECUENCIA ⟨…⟩ 17 3 ⟨…⟩ 18 5 ⟨…⟩ 19 6 ⟨…⟩ 2 Media Moda Mediana Rango 8 . Complete las siguientes igualdades ⟨…⟩ a ) 7 | ( ⟨…⟩ / ⟨…⟩ : ⟨…⟩ : ⟨…⟩ ; 17 : 3 ; 18 : 5 ; 19 : 6 ; ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ : ⟨…⟩ ; ⟨…⟩ 2 . | Tabla de dos bloques en línea; cabecera de la tabla de respuesta omitida |
| DIF-019 | 2022_ordinaria | M8 | tipografía equivalente | 103 ⟨…⟩ 106 ⟨…⟩ 107 ⟨…⟩ 105 | 10³ ⟨…⟩ 10⁶ ⟨…⟩ 10⁷ ⟨…⟩ 10⁵ | Superíndices que la capa de texto pierde (10³, 2², cm³) |
| DIF-020 | 2022_ordinaria | M9 | forma | — | ) ⟨…⟩ ) | Separadores de la tabla o de la lista copiada en línea |
| DIF-021 | 2022_ordinaria | M10 | figura | — | [Figura: tres ortoedros apilados. Superior: c = 0,1 dm, b = 2 cm, a = 80 mm. Central: d = 0,3 dm, e = 2,5 cm, f = 0,09 m. Inferior: g = 0,0012 hm, i =… | Figura descrita entre corchetes |
| DIF-022 | 2022_ordinaria | M10 | tipografía equivalente | cm3 | cm³ | Superíndices que la capa de texto pierde (10³, 2², cm³) |
| DIF-023 | 2024_ordinaria | L6 | forma | Término Sinónimo Antónimo | , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , ⟨…⟩ , | Cabecera de la tabla de respuesta omitida; la columna, en una línea con comas |
| DIF-024 | 2024_ordinaria | L8 | forma | Definición Indicación Palabra | — | Cabecera de la tabla de respuesta omitida |
| DIF-025 | 2024_ordinaria | L9 | forma | Palabra Derivadas | , ⟨…⟩ , ⟨…⟩ , | Cabecera de la tabla de respuesta omitida; la columna, en una línea con comas |
| DIF-026 | 2024_ordinaria | M1 | forma | — | / ⟨…⟩ / | Separadores de la tabla o de la lista copiada en línea |
| DIF-027 | 2024_ordinaria | M1 | tipografía equivalente | 22 ⟨…⟩ 42 | 2² ⟨…⟩ 4² | Superíndices que la capa de texto pierde (10³, 2², cm³) |
| DIF-028 | 2024_ordinaria | M2 | figura | Descomponga de forma polinómica las siguientes cantidades ⟨…⟩ a ⟨…⟩ 90 . 670 . 304 | [ 3 / 5 + 1 / 4 × 2 / 3 ] ⟨…⟩ [ ( 1 + 1 / 5 ⟨…⟩ × 16 / 4 ] | Operación combinada en imagen, transcrita (imagen de la pág. 9) |
| DIF-029 | 2024_ordinaria | M7 | forma | b ) | [Figura: recipiente A, prisma de base cuadrada de 130 mm de lado y 22 cm de altura; recipiente B, prisma de base pentagonal de 12,5 cm de lado, 85,7 m… | Letras a) y b) en una columna aparte en el PDF |
| DIF-030 | 2024_ordinaria | M8 | forma | Punto Cuadrante | — | Cabecera de la tabla de respuesta omitida |
| DIF-031 | 2024_ordinaria | M9 | forma | ) b | b ) | Letras a) y b) en una columna aparte en el PDF |
| DIF-032 | 2026_aplazada | L4 | forma | — | / ⟨…⟩ / ⟨…⟩ / ⟨…⟩ / | Separadores de la tabla o de la lista copiada en línea |
| DIF-033 | 2026_aplazada | L7 | forma | — | / ⟨…⟩ / | Separadores de la tabla o de la lista copiada en línea |
| DIF-034 | 2026_aplazada | L8 | forma | Definición | / ⟨…⟩ : ⟨…⟩ ( ⟨…⟩ ) · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · | Separadores de la tabla o de la lista copiada en línea |
| DIF-035 | 2026_aplazada | L9 | forma | — | / ⟨…⟩ / | Separadores de la tabla o de la lista copiada en línea |
| DIF-036 | 2026_aplazada | M6 | forma | 7 ⟨…⟩ Un depósito con forma de prisma rectangular mide 2 , | ( ⟨…⟩ \| ⟨…⟩ : ⟨…⟩ \| ; ⟨…⟩ \| ; ⟨…⟩ \| ; ⟨…⟩ \| ⟨…⟩ ) | Separadores de la tabla o de la lista copiada en línea |
| DIF-037 | 2026_ordinaria | L4 | forma | Palabra Prefijo | Palabra / Prefijo / | Tabla; el OCR desordena la cabecera (imagen de la pág. 5) |
| DIF-038 | 2026_ordinaria | L7 | forma | Explicación | / ⟨…⟩ / Explicación | Tabla; el OCR desordena la cabecera (imagen de la pág. 7) |
| DIF-039 | 2026_ordinaria | L8 | forma | — | / | Separadores de la tabla o de la lista copiada en línea |
| DIF-040 | 2026_ordinaria | L9 | forma | Definición ⟨…⟩ Término ⟨…⟩ 5 . Narrador ⟨…⟩ 6 . Oración ⟨…⟩ 7 . Pronombre ⟨…⟩ 8 . Sustantivo ⟨…⟩ G 10 ⟨…⟩ Analice sintácticamente la siguiente oración… | / ⟨…⟩ : ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · ⟨…⟩ · 5 ⟨…⟩ Narrador · 6 . Oración · 7 . Pronombre · 8 . Sustantivo ( G ) | Tabla a dos bloques; el OCR desordena las celdas (imagen de la pág. 9) |
| DIF-041 | 2026_ordinaria | M4 | forma | Resultado m dm cm hm ⟨…⟩ 3 2 4 ⟨…⟩ 6 7 5 8 6 5 . La siguiente tabla representa los tiros libres encestados por un jugador de baloncesto en cinco parti… | ( ⟨…⟩ \| hm \| ⟨…⟩ \| m \| dm \| cm \| Resultado : 3 km , 2 hm → ⟨…⟩ ; ⟨…⟩ dam ⟨…⟩ 4 m ; 7 hm , 6 cm ; 8 m , 5 dm ; 6 km . ) | Tabla en línea; el OCR desordena las celdas (imagen de la pág. 12) |
| DIF-042 | 2026_ordinaria | M5 | forma | ° 3 . ° ⟨…⟩ ° 5 ⟨…⟩ ° ⟨…⟩ ° Partidos ⟨…⟩ 12 10 14 16 8 ⟨…⟩ 5 7 12 10 9 ⟨…⟩ Probabilidad ⟨…⟩ 6 ⟨…⟩ Una asociación vende 240 entradas para una actividad… | ( Partidos : ⟨…⟩ º , ⟨…⟩ º , 3 ⟨…⟩ º , ⟨…⟩ º , 5 . º . ⟨…⟩ : 12 , 10 , 8 , 14 , 16 . ⟨…⟩ 9 , 7 , 5 , 10 , 12 ⟨…⟩ ) | Tabla en línea; el OCR desordena las celdas (imagen de la pág. 13) |
| DIF-043 | 2026_ordinaria | M7 | figura | — | [Figura: zona en forma de L de 10 m de ancho total; parte izquierda de 8 m de alto; a la derecha, un rectángulo de 4 m de ancho y 3 m de alto; dentro … | Figura descrita entre corchetes |
| DIF-044 | 2026_ordinaria | M8 | forma | 2 5 10 9 ⟨…⟩ 246 315 540 913 720 ⟨…⟩ . En una encuesta sobre actividades extraescolares ⟨…⟩ complete la tabla de frecuencias | ( ⟨…⟩ : 2 \| 3 \| 5 \| ⟨…⟩ \| 10 ; 246 ⟨…⟩ 315 , 540 , 913 , 720 . ) | Tabla en línea; el OCR pierde la columna «3» y desordena (imagen de la pág. 15) |
| DIF-045 | 2026_ordinaria | M9 | forma | Frecuencia relativa ⟨…⟩ Ajedrez 5 ⟨…⟩ Baloncesto ⟨…⟩ 10 ⟨…⟩ Calcule cuánto miden en la realidad las siguientes medidas tomadas en un plano | ( ⟨…⟩ \| ⟨…⟩ \| Frecuencia relativa : Ajedrez 5 \| ⟨…⟩ ; ⟨…⟩ \| ; Baloncesto \| ⟨…⟩ ; ⟨…⟩ \| ; ⟨…⟩ \| ⟨…⟩ ) | Tabla en línea; el OCR desordena las celdas (imagen de la pág. 15) |
| DIF-046 | 2026_ordinaria | M10 | forma | Medida real Escala utilizada ⟨…⟩ 1 ⟨…⟩ 200 ⟨…⟩ 8 ⟨…⟩ 4 , 2 cm | ( ⟨…⟩ \| Escala utilizada ⟨…⟩ \| 1 : 200 ; 8 cm \| ⟨…⟩ ; 4 , 2 ⟨…⟩ \| ⟨…⟩ ; ⟨…⟩ \| ⟨…⟩ . ) | Tabla en línea; columna de respuesta omitida (imagen de la pág. 16) |

Los fragmentos se muestran como los compara el script: palabras y signos separados por un espacio (así no cuentan los saltos de línea ni el sangrado). «⟨…⟩» separa trozos no contiguos; «—» es «nada».

## Correcciones del texto de referencia (errores del OCR)

| Examen | Texto extraído | En el PDF | Verificación |
|---|---|---|---|
| 2026_ordinaria | «pronomore» | «pronombre» | imagen de la pág. 6 del PDF (01/12/2026); ya en CORRECCIONES_OCR.md §1 |
| 2026_ordinaria | «el numero, el» | «el número, el» | imagen de la pág. 6 del PDF (01/12/2026); ya en CORRECCIONES_OCR.md §1 |
| 2026_ordinaria | «Tómese T = 3,14» | «Tómese π = 3,14» | imagen de la pág. 14 del PDF (01/12/2026); ya en CORRECCIONES_OCR.md §1 |
| 2026_ordinaria | «Escriba SI/NO» | «Escriba SÍ/NO» | imagen de la pág. 15 del PDF (01/12/2026): el PDF lleva tilde; el OCR la perdió |

## Diferencias corregidas en los datos (encargo SINMAC, 01/12/2026)

| Examen | Pregunta | Antes (app) | Ahora (literal al PDF) | Motivo |
|---|---|---|---|---|
| 2019_ordinaria | M7 | (Tabla: Candidatos \| Frecuencia absoluta \| Frecuencia relativa \| %) | (Candidatos \| Frecuencia absoluta \| Frecuencia relativa \| %) | Palabra añadida «Tabla:» |
| 2022_ordinaria | M7 | TEMPERATURAS REGISTRADAS EN ABRIL (temperatura en °C: frecuencia): | TEMPERATURAS REGISTRADAS EN ABRIL (TEMPERATURA (º C) / FRECUENCIA): | Cabecera de la tabla reescrita («temperatura en °C: frecuencia»): se copia la del PDF |
| 2026_aplazada | L8 | Términos: 1. Sustantivo común (I) | Término / Definición: 1. Sustantivo común (I) | «Términos» por la cabecera «Término / Definición» del PDF |
| 2026_ordinaria | L9 | Términos: 1. Adjetivo | Término / Definición: 1. Adjetivo | «Términos» por la cabecera «Término / Definición» del PDF |
| 2026_ordinaria | M4 | (Tabla con columnas km \| hm \| dam \| m \| dm \| cm \| Resultado. Filas: 3 km, 2 hm → 3200 m; | (km \| hm \| dam \| m \| dm \| cm \| Resultado: 3 km, 2 hm → 3200 m; | Palabras añadidas «Tabla con columnas» y «Filas» |
| 2026_ordinaria | M5 | (Partidos 1.º a 5.º. Tiros | (Partidos: 1.º, 2.º, 3.º, 4.º, 5.º. Tiros | Resumen «1.º a 5.º»: se copian las cinco columnas |
| 2026_ordinaria | M8 | (Divisible entre 2 \| 3 \| 5 \| 9 \| 10. Números: 246, 315, 540, 913, 720.) | (Divisible entre: 2 \| 3 \| 5 \| 9 \| 10; 246, 315, 540, 913, 720.) | Palabra añadida «Números:» |

**Preguntas marcadas «solo consulta»:** ninguna: dejar el texto literal no rompe ningún ítem de juego (los exámenes oficiales solo se usan en el Modo Tribunal, con autoevaluación).

**Pendientes de verificar en el Mac:** ninguna: los PDF están en el repositorio y las dudas se resolvieron con la imagen de la página.

