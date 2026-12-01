# Estado del proyecto

**Fase actual:** 07 (calidad y TestFlight) · **Terminada y fusionada en `main`**. Sin subir a TestFlight: falta la membresía de Apple Developer.
**Siguiente:** beta con opositores (en cuanto haya membresía y app en App Store Connect) y después la fase 08 (ficha de la App Store).
**Última actualización:** 2026-12-01

## Encargo SINMAC (revisor de preguntas y enunciados oficiales) — rama `contenido/revisor-sinmac`, **pendiente de compilar y fusionar desde el Mac**

Hecho en la nube, sin Mac ni Xcode. No se ha fusionado en `main`.

| Parte | Resultado | Evidencia |
|---|---|---|
| Volcado | ✅ El motor compila en **Linux** (Swift 6.0.3): 182.200 ítems (200 semillas × 6 niveles × 152 plantillas), 135 estáticos y 108 sesiones diarias simuladas con `ConstructorSesion` | `tools/revisor/exportar.sh`, D-181 |
| Revisor | 147 aprobadas: **17 verde, 28 ámbar, 102 rojo** (65 de ellas solo por la diversidad de esqueletos, B2). 0 ítems con dos correctas y 0 enunciados rotos. `comprobar.py` **falla** hasta que decida la dirección | `docs/revision/REVISOR_INFORME.md`, `revisor.json`, `MUESTRA_HUMANA.md` |
| Tests del revisor | ✅ 23 en verde (Python) | `python3 -m unittest discover -s tools/revisor/tests` |
| Enunciados oficiales | ✅ 46 diferencias admitidas en 44 preguntas; 7 corregidas en los datos para que sean literales; 0 por verificar en el Mac | `docs/legal/DIFERENCIAS_OFICIALES.md`, `tools/legal/comprobar_oficiales.py`, D-184 |
| Documentación | ✅ AdMob G (D-183); ERR.MAT.EST.CENTRAL.10 y .11 aprobados (D-182) | CLASIFICACION_EDAD.md, PENDIENTES_PROPIETARIO.md §5 |

**En el Mac, antes de fusionar:** `xcodebuild test` (cambian 7 enunciados de `Content/tribunal/` y no se ha tocado Swift de la app), archive Release, `python3 scripts/comprobar_derechos.py`, `python3 tools/legal/comprobar_oficiales.py` y `python3 tools/revisor/revisar.py --exportar` (con el `swiftc` de Xcode). La línea del comprobador del revisor (`&& python3 tools/revisor/comprobar.py`) se añade al flujo cuando la dirección decida sobre el informe.

## Fase 07 — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §0 Decisiones de la 05L | ✅ CENTRAL.8/.9 aprobados; mediana y rango desde una tabla (G07, G08; errores propios .10 y .11); 2022 O 17 → sí; cobertura **sí 45,3 %**, sí + parcial 85,6 %; agrupación de FREC.4/.5 registrada; reinstalada en el iPhone | D-171, `Fase07TablasTests` |
| §1.1 Test intermitente | ✅ Causa: `ImageRenderer` devuelve una imagen vacía si el render llega mientras la app arranca (0,8649 = referencia contra ceros). **10 de 10** pasadas seguidas en verde | D-178 |
| §1.2 Migración | ✅ `EsquemaProgresoV1` + `PlanMigracionProgreso`; almacén anterior y V1 sin pérdidas; archivo dañado → copia en `Copias/`, anotación y almacén limpio; regla para cambios futuros | D-172, `MigracionProgresoTests` |
| §1.3 Cierres | ✅ 0 `try!`, `as!` y `fatalError`; desempaquetados fuera de los generadores 19 → 3 (comentados); en los generadores, 128 invariantes cubiertos por 200 × 6 | D-173 |
| §1.4 Sin conexión | ✅ El aprendizaje no usa la red. Premium sin productos: aviso propio con «Reintentar» (antes, error técnico de StoreKit) | D-180, `testPremiumSinConexion` |
| §2 Accesibilidad | ✅ Auditoría completa (9 patrones, secundarias, Tribunal, AX5 y modo oscuro): 74 → 0 problemas de la app; paleta AA en los dos temas (mín. 5,44:1) | D-179 |
| §3 Rendimiento | ✅ Arranque en frío en el iPhone (Release) **0,43 s**; hilo principal < 250 ms (máx. 205 ms); reposo 0 s de CPU; ronda 66,6 MB | D-180 |
| §4 Textos | ✅ 147 plantillas × 1.200 casos y estáticos: 0 fallos mecánicos; interfaz sin faltas (corrector de macOS) | D-174 |
| §5 Derechos | ✅ `scripts/comprobar_derechos.py` en verde; dos citas de Salinas retiradas; SHA-256 completos; registro al día | D-175, `REGISTRO_DERECHOS.md` |
| §6 Web | ⚠️ Lista en `docs/web/` y enlazada en la app; **sin publicar** (no hay `gh`): 3 pasos para el propietario | D-176 |
| §7 TestFlight | ⚠️ Versión 1.0 (1), `ITSAppUsesNonExemptEncryption = NO`, `--testflight`, guía y textos. **No subido**: el equipo no tiene membresía del programa ni cuenta de App Store Connect | D-177 |
| Tests unitarios | ✅ **1.057 en verde**, 0 fallos y 1 omitido (`ESTIMAR`) | `xcodebuild test -only-testing:EduculterTests` |
| Tests de interfaz | ⚠️ **40 de 41 en verde.** Batería completa: 34 en verde y 6 fallos. Corregidos y repetidos en verde: 4 por mi cambio de las ayudas de auditoría (D-179) y Premium sin conexión, que llevó al arreglo de la pantalla. Además, el PDF pasa en su propio test. **Sigue en rojo `AccesibilidadCompletaUITests/testTribunalYSimulacros`**: sin hallazgos de la app en la última pasada; falla por el tiempo agotado del auditor de XCTest en la pantalla del Tribunal (que pasa en `testInicioCaminoYTribunal`) y por un contraste bajo el difuminado de la barra en el informe, ya abierto desplazado (texto a 13:1). No se ha relajado el test | `-only-testing:EduculterUITests` |
| Archive Release | ✅ 0 avisos; `comprobar_archive.sh --testflight` sin bloqueos (avisa por los IDs de AdMob); en modo App Store bloquea solo por AdMob; sin `pendiente/` ni IDs de prueba | `build/Educulter.xcarchive` |
| iPhone físico | ✅ Versión 1.0 (1) instalada y abierta; arranque en frío medido en él | `devicectl` |
| Capturas | 4: inicio-ax5, premium-sin-conexion, mediana-desde-tabla, informe-tribunal. Sin «juego con VoiceOver» (el cursor de VoiceOver no sale en las capturas del simulador) ni «web publicada» (aún sin publicar) | [docs/capturas/07/](docs/capturas/07/) |

## Pendiente (07)
1. Propietario: membresía de Apple Developer, acuerdo de pago, app y productos en App Store Connect, grupos de TestFlight (PENDIENTES_PROPIETARIO.md §1–§4 bis).
2. Propietario: publicar la web (§8) y dar el correo de contacto (§9).
3. ~~Dirección: aprobar ERR.MAT.EST.CENTRAL.10 y .11.~~ Aprobados (D-182).

## Fase 05L — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §0 Decisiones de la 06 | ✅ D-161 confirmada, con punto bloqueante y `scripts/comprobar_archive.sh`; bundle ID `com.educulter.app` (alternativo en `PENDIENTES_PROPIETARIO.md`); D-157 aceptada; aviso de StoreKitTest documentado; 4 textos de la 05K y el truco de LEN.CLA.VAR.T01 con el texto de la dirección | D-163–D-165, `Fase05LCasosTests` |
| §2 MAT.EST.FREC | ✅ «Datos vivos»: fichas, tabla, barras que crecen y sectores; niveles 1–6; 6 errores; oráculo independiente; nivel 4 = 2026 O 15 y O 19 | D-166, `Fase05LPropiedadesTests` (200 semillas × 6 niveles) |
| §3 MAT.EST.CENTRAL | ✅ Media, moda («las dos»), mediana (N par), media desde tabla y rango; 5 errores nuevos (+2 propios); una sola opción correcta por ítem de elección | D-167 |
| §4–§5 | ✅ Tarjetas FREC.T01 y CENTRAL.T01 con el texto de la dirección; Camino, sesión diaria y «Por bloques»; `recuento.json` regenerado; cobertura: sí 44,6 %, sí + parcial 85,6 % | D-168 |
| Tests unitarios | ✅ Batería completa: **890 en verde**, 2 fallos y 1 omitido (`ESTIMAR`). Corregidos: 4 porqués de «Datos vivos» de más de 70 caracteres (`coherencia`, repetida en verde con las suites de la 05L). El otro, `PersonajesV3Tests/instantanea(tilde)`, es intermitente y anterior (el primer render del proceso sale vacío; el render guardado es idéntico byte a byte a la referencia; repetido, en verde) | `xcodebuild test` |
| StoreKit | ✅ La batería se quedaba colgada: simulador en modo Sandbox (D-170). 7 de 7 en verde tras borrar el simulador, con límite de 3 min por test y 30 s de espera | `ServicioAccesoStoreKitTests` |
| Accesibilidad | ✅ `AccesibilidadUITests` 6 de 6 con la pantalla nueva (`testPantallasFase05L`, 5 escenas). Corregido en la app lo que salió (D-169) | `-only-testing` |
| Avisos del compilador | ✅ 0 en la app y en el archive (aparte el de la cabecera de StoreKitTest en los targets de tests, D-164) | logs |
| Archive Release | ✅ `clean archive` correcto, no subido. `scripts/comprobar_archive.sh`: bundle `com.educulter.app`, sin `pendiente/` ni IDs de prueba de Google; **bloquea** solo por los IDs de AdMob pendientes del propietario (esperado) | `build/Educulter.xcarchive` |
| iPhone físico | ✅ Instalada y abierta con el bundle nuevo («iPhone de Alejandro»); la antigua (`com.educulter.dev`) y su runner de tests, desinstalados con `devicectl`. Xcode creó solo el perfil de desarrollo del bundle nuevo (firma automática) | `devicectl` |
| Capturas | 5 en el simulador: recuento-fichas, barras-creciendo, nivel4-perfil-examen, sectores y media-desde-tabla | [docs/capturas/05L/](docs/capturas/05L/) |

## Pendiente (05L)
1. IDs reales de AdMob y registro del bundle en App Store Connect (propietario, `PENDIENTES_PROPIETARIO.md`).
2. Mediana y rango desde una tabla (2022 O 17 sigue «parcial») y listas de 30 datos (2024 O 20).
3. `PersonajesV3Tests/instantanea`: intermitente en el primer render (fase 07).

## Fase 06 — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §0 Decisiones de la 05K | ✅ D-137–139, D-143 y D-144 confirmadas; D-137 sustituida (D-155); `docs/revision/ERRORES_05K.md` con los 23 errores; pronombres en LEN.CLA.VAR (D-150); recuento precalculado en `Content/recuento.json` (D-151) | `Fase05KCasosTests/pronombres`, `DebugYRecuentoTests` |
| §1 Premium | ✅ StoreKit 2: grupo «Premium» (mensual 9,99 €, anual 49,99 €, 7 días gratis) en `Educulter.storekit`; `ServicioAcceso` sobre `currentEntitlements` y `Transaction.updates`, con caché sin conexión; tabla de acceso con la corrección de la dirección (D-152); pantalla Premium y hoja de bloqueo; Ajustes > Premium y «Gestionar suscripción»; Premium simulado solo en Debug | D-152–D-155, `ServicioAccesoStoreKitTests` |
| §2 Anuncios | ✅ Google Mobile Ads 13.13.0 y UMP 3.1.0 (SPM, versión exacta); solo intersticiales; `PoliticaAnuncios` pura; UMP → ATT → SDK desde el día 3 en Hoy; IDs de Release `PENDIENTE` que fallan en seguro; Info.plist (GAD, 50 SKAdNetwork, ATT); `PrivacyInfo.xcprivacy`; propuesta de etiquetas | D-156–D-160 |
| Tests unitarios | ✅ **849 en verde**, 0 fallos y 1 omitido (`ESTIMAR`). Los 7 de StoreKit, repetidos 3 veces seguidas en verde | `xcodebuild test -only-testing:EduculterTests` |
| Tests de interfaz | ✅ Nuevo: `TribunalUITests.testGratisSimulacroAbreHojaYPantallaPremium`. Afectados: Tribunal 2/2, Modos 5/5, Recorrido 1/1 y Accesibilidad 5/5 (con la hoja de bloqueo y la pantalla Premium) | `-only-testing` |
| Accesibilidad | ✅ Corregido lo que salió: hoja a toda altura con fondo opaco (texto recortado y contraste), enlaces del pie con 44 pt y candado sin texto en las filas del Tribunal. Se descartan solo los textos que dibuja StoreKit en los botones de los planes. Inicio y la 05K fallaron en la pasada desplazada con el simulador en mal estado, igual que `main`; tras borrar el simulador, pasan | D-162 |
| Arranque (simulador, Release, mediana de 5) | Antes 3,68–3,72 s; después 3,91–3,94 s (+0,2 s, 6 %), medidos seguidos en las mismas condiciones. El SDK no se inicializa los días 1–2: la diferencia es de enlazarlo | `RendimientoUITests` |
| Fallar en seguro | ⚠️→✅ Con `GADApplicationIdentifier = PENDIENTE`, la app de Release se cerraba al arrancar (validación del SDK). Con el marcador de ceros arranca y no hay anuncios | D-161 |
| Avisos del compilador | ✅ 0 en la app y en el archive. ⚠️ En los dos targets de tests, 1 aviso de la cabecera de Apple `StoreKitTest/SKTestTransaction.h` (`SKPaymentTransactionState` obsoleto en iOS 18), al importar StoreKitTest; no es código nuestro | `build-for-testing` limpio |
| Archive Release | ✅ Sin `pendiente/`, sin `3940256099942544` en el `.app`, sin el interruptor de Debug (`ajusteSimularPremium`, «Desarrollador»: 0 apariciones en el binario), sin el `.storekit`; con `PrivacyInfo.xcprivacy`, `recuento.json` y 50 SKAdNetwork | `xcodebuild archive` |
| iPhone físico | ✅ Instalada y abierta por cable («iPhone de Alejandro») | `devicectl` |
| Capturas | 5 en el simulador: premium, hoja-bloqueo, ump-eee, intersticial (de prueba de Google) y privacidad-anuncios | [docs/capturas/06/](docs/capturas/06/) |

## Pendiente (06)
1. Lo del propietario: membresía, acuerdo de pago, productos e IDs de AdMob (`docs/legal/PENDIENTES_PROPIETARIO.md`).
2. URL de la política de privacidad y cuestionario de App Store Connect (fase 08).
3. Revisión de los 23 errores de la 05K por la dirección (`docs/revision/ERRORES_05K.md`).

## Fase 05K — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §1 MAT.GEO.VOL | ✅ «Capas y sólidos»: mecánica `figuraVolumen`, isométrica con `Path`, cubos por capas (peldaños 1–2), 6 niveles, 10 errores | D-145, `Fase05KTests` |
| §2–§4 | ✅ Sucesos (4 plantillas, baraja de 40), palabras variables (2) y diccionario (lema y orden RAE 2010) | D-144, D-146 |
| §5 Teoría | ✅ 3 tarjetas nuevas y DICC.T01 completa, con el texto literal | `Fase05KIntegracionTests` |
| §6 Integración | ✅ Camino, sesión diaria y «Por bloques» (ya no anota «no incluye»); cobertura: sí 42,4 %, sí + parcial 83,5 % | D-148 |
| Anexo de la 05J | ✅ ERR.LEN.ORT.CTX.1 literal (D-143), D-140, D-141, D-142; FR.0088/0089 y páginas de las figuras (D-147) | |
| Tests unitarios | ✅ **816 en verde** y 1 omitido (`ESTIMAR`). Fallaron 2 y se corrigieron: gemelo del ejemplo resuelto (espacio muestral con un solo caso) y no determinismo del orden alfabético (orden de un `Dictionary`); se repitieron sus suites en verde | `xcodebuild test` |
| Tests de interfaz | ✅ `AccesibilidadUITests` (nuevo, 4 de 4) y los afectados: Recorrido parte 2, Piloto y Tribunal (5 de 5) | `-only-testing` |
| Rendimiento | ✅ Progreso se congelaba: el recuento de preguntas iba en el hilo principal (253 s en el simulador con los generadores nuevos). Ahora va en segundo plano y los generadores nuevos guardan sus listas en caché (51 s) | `PantallaProgreso` |
| Avisos del compilador | ✅ 0 | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, no subido; 94 archivos, nada de `pendiente/` | |
| iPhone físico | ❌ Vuelve a fallar: se desconecta durante la instalación (`com.apple.mobiledevice error -402652910 (0xE8000112)`, «The peer is no longer reachable») y después queda no disponible (`CoreDeviceError 4016`) | `devicectl` |
| Capturas | 5 en el simulador: cubos, volumen-nivel4, espacio-baraja, palabras-variables, orden-alfabetico | [docs/capturas/05K/](docs/capturas/05K/) |

## Pendiente (05K)
1. Instalar en el iPhone del propietario (error de conexión del dispositivo, no de la app).
2. El recuento de «Preguntas disponibles» sigue tardando (51 s en el simulador, en segundo plano).
3. Auditoría completa de accesibilidad en la fase 07.

## Fase 05J — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §1–§3 Tribunal v2 | ✅ Muestra SIM.DEMO.01 y SIM.OR.01–03 (catálogo con SHA-256 comprobado), en la app o en PDF A4; reloj desde la hora de inicio (no se pausa) y entrega automática; corrección con 3 criterios en centésimas, «revisión pendiente» y penalización aparte; intentos en SwiftData (uno activo por simulacro) | D-137, `SimulacrosEscritosTests` |
| Convocatorias anteriores | ✅ Modo examen en 2017 O y 2026 A (completas); el resto, repaso con motivo; tabla de 2026 A · M6 estructurada | `ConvocatoriasTests` |
| §4 Lote 06 | ✅ 36 tarjetas, LEN.ORT.CTX (118 frases, G01 aprobada), remedio estático y 8 errores etiquetados; + ERR.LEN.ORT.CTX.1 (121 errores) | D-138, `Lote06Tests` |
| Tests unitarios | ✅ **764 en verde** y 1 omitido (informe opcional `ESTIMAR`). La pasada completa dio 2 fallos de la plantilla nueva (distractores sin error y complejidad por niveles), corregidos; se repitieron solo esas suites (134 en verde) | `xcodebuild test` |
| Tests de interfaz | ✅ **13 de 13**: `TribunalUITests` (nuevo) y los de Piloto, Modos y SesionDiaria. Corregidos: botón Borrador de la ronda (área táctil), Rayos X (título recortado, etiqueta con puntuación) y un bucle de la cuenta atrás en las salas del Tribunal | `-only-testing` |
| Avisos del compilador | ✅ 0 (Debug, tests y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido**; 94 archivos en el .app, **nada de `pendiente/`** | `find` sobre el .app |
| iPhone físico | ⏳ Pendiente: el dispositivo aparece como no disponible (error 4016); se instala cuando el propietario lo conecte | `devicectl` |
| Capturas | 6: tribunal, escrito-mapa, papel, pdf, correccionEscrito, informeEscrito (simulador) | [docs/capturas/05J/](docs/capturas/05J/) |

## Pendiente (05J)
1. Instalar la versión final en el iPhone del propietario.
2. Accesibilidad del Tribunal v2 implementada, sin auditoría completa (Fase 07).

## Fase 05I — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §0 Decisiones de la 05H | ✅ `ambigua` en `frases.json` (2 frases), respetado en el hueco y el Editor; «Esquema del análisis» | D-135 |
| §1 Datos del Tribunal | ✅ 7 exámenes y 139 preguntas en uso; anulada, textos protegidos y 4 figuras remitidas al cuadernillo; reparto igual sin pesos documentados | D-130, D-131 |
| §2 Plano y simulacro | ✅ Plano de 10 + 10; simulacro de 20 preguntas aprobadas de dificultad 4–5 (200 semillas: fiel al plano ±1, reproducible) | D-133, `TribunalTests` |
| §3–§5 Sala, borrador, corrección e informe | ✅ Cuenta atrás con avisos y entrega automática, mapa, marcar, entregar; reanudación; PencilKit; autoevaluación con rúbrica; nota orientativa, «Apto», evolución e informe con «Repasar ahora» | D-132, D-134 |
| §6 Monetización | ✅ `AccesoTribunal` (hoy, «permitido»); sin SDK | D-134 |
| Tests unitarios | ✅ 748 en verde (la primera pasada se cayó por un fallo de un test nuevo, corregido; se repitió la batería completa) | `xcodebuild test` |
| Tests de interfaz | No se rompió ninguno (los cambios de interfaz no tocan identificadores usados) | — |
| Avisos del compilador | ✅ 0 (Debug, tests y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada por conexión inalámbrica y abierta | `devicectl` |
| Capturas | 6: entrada, sala con mapa y cuenta atrás, borrador, autoevaluación, resultado con sello e informe | [docs/capturas/fase05i/](docs/capturas/fase05i/) |

## Pendiente (05I)
1. Accesibilidad del Tribunal y del borrador implementada, **sin auditar** (Fase 07).
2. Decisiones para la dirección: ver el informe (claves estructuradas para corregir solas las preguntas oficiales, páginas de las figuras, frases ambiguas).

## Fase 05H — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §0 Decisiones de la 05G | ✅ INFER.0003/0004 sin coincidir (misma sesión ni días seguidos); O-15 parcial; «Restar el hueco» siempre, con pista si no hay hueco; opciones nuevas en 6 ítems | D-123, `JuegosLenguaTests` |
| §1 Pendientes de la 05E | ✅ Misiones retiradas; descanso en Hoy con el personaje del área; «Hacer el diagnóstico» rehace el plan | D-129 |
| §2 Inventario | ✅ 70 palabras, 36 competencias sin tarjeta, formatos y 8 distractores sin etiquetar | [docs/lotes/LOTE06_INVENTARIO.md](docs/lotes/LOTE06_INVENTARIO.md) |
| §3–§6 Juegos | ✅ Rayos X, Editor, Fábrica, recursos con Detective y glosario; 200 semillas por plantilla con oráculo | D-124–D-127, `JuegosLenguaTests` |
| Tests unitarios | ✅ 735 en verde (una pasada completa tras corregir recuentos, fixtures migrados y oráculos); tras el arreglo del sujeto omitido, las 4 suites afectadas otra vez en verde | `xcodebuild test` |
| Tests de interfaz | ✅ Solo los rotos: demostración de mecánicas y rondas de Lengua, 2 de 2 | `RondaUITests`, `RondasLenguaUITests` |
| Avisos del compilador | ✅ 0 (Debug, tests y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada y abierta (versión final) | `devicectl` |
| Capturas | 5: Rayos X a mitad, esquema final, Editor, Fábrica y Detective | [docs/capturas/fase05h/](docs/capturas/fase05h/) |
| Cobertura del examen | sí 38,8 % → **40,3 %** · sí + parcial 69,1 % → **77,7 %** (139 preguntas) | `equivalencias.json` |

## Pendiente (05H)
1. Accesibilidad de Rayos X y del Editor implementada (etiquetas, alternativa por toque al arrastre), **sin auditar** (Fase 07).
2. Decisiones para la dirección: ver el informe.

## Fase 05G — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| §0 Fase 05F | No existe rama ni prompt de la 05F: no hay Rayos X, Editor, Fábrica, Detective ni Glosario | `git branch -a` |
| §1.1 Orden de opciones | ✅ Barajadas por ronda e ítem; en 200 sesiones la correcta cae en cada posición entre el 15 % y el 35 % | D-122, `JuegosTests` |
| §1.2 y §1.3 | 6 ítems de comprensión con la correcta más larga (listados, sin cambiar datos); OF.2017.O-6 y OF.2022.O-4 a «parcial» | CONTENIDOS, `equivalencias.json` |
| §2 Contrato de intento | ✅ Pista, reintento y solución; dominio solo a la primera y sin ayudas; «en progreso» no mueve Leitner; variante a los 2 días | D-116, D-117, `JuegosTests` |
| §3 Patrones | ✅ 9 patrones; las mecánicas actuales asignadas | D-115 |
| §4 J46 | ✅ 3 pasos sobre el mismo texto, 5 textos (2 nuevos) | D-118 |
| §5 J63 | ✅ 6 niveles; 200 semillas por nivel con oráculo de polígono, todas las descomposiciones suman el total | D-119, `JuegosTests` |
| §6 Integración | ✅ Sesión (actividad completa y variante), Camino, Rescate; ítems por datos (INFER.0004 y AREA.0001 en borrador) | D-120 |
| Tests unitarios | ✅ 688 casos: 660 en verde a la primera; 28 fallos por recuentos de contenido y oráculos de los generadores nuevos, corregidos y repetidas esas suites (0 fallos) | `xcodebuild test` |
| Tests de interfaz | ✅ Solo los afectados (sesión diaria y recorrido): 5 de 5 en verde | `SesionDiariaUITests`, `RecorridoParte2UITests` |
| Avisos del compilador | ✅ 0 (Debug, tests y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada y abierta (proceso en marcha) | `devicectl` |
| Capturas | 6: J46 paso 1 con pista, J46 resumen con criterios, J63 estrategia, J63 cortes, J63 con error explicado, variante sin ayudas | [docs/capturas/fase05g/](docs/capturas/fase05g/) |

## Pendiente (05G)
1. Accesibilidad implementada (descripción de la figura para VoiceOver, alternativas por toque), **sin auditar** (Fase 07).
2. Decisiones para la dirección: ver el informe.

## Fase 05E parte 2 — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Test de 1000 historiales de `ConstructorSesion` | ✅ En verde. Causa raíz en el constructor (no en el test): se corrigió la colocación pieza a pieza | D-108 |
| Identidad editorial (logo v5) | ✅ Paleta, fuentes del sistema, estilo plano, personajes recoloreados, `MarcaView` y lanzamiento | D-109, `PaletaTests`, `PersonajesV3Tests` |
| Interfaz de §3 y §4 | ✅ Hoy, resumen, Rescate por error, errores en Progreso, Ajustes (meta y descanso), peldaños | D-111, `SesionDiariaUITests` |
| §5 ejemplos resueltos | ✅ Pasos con porqué en 15 generadores y `oracionSimple`; ejemplo + gemelo; retirada de ayudas; «Nivel examen» | D-112, `PasosResueltosTests`, `EjemploResueltoTests` |
| Distractores estáticos sin etiquetar | 13, todos de competencias sin errores en el catálogo (se quedan así) | D-113 |
| Tests unitarios | ✅ **662** en verde (batería completa) | `xcodebuild test` |
| Tests de interfaz | ✅ 23 de interfaz: la batería completa dio 9 fallos (adaptación a la interfaz nueva); corregidos y repetidos hasta 0 fallos | t17, t32, t33 |
| Cobertura | ✅ Core **96,0 %** · Features 87,6 % · App 83,8 % | `xccov` |
| Auditoría de accesibilidad | ✅ Sin incidencias en claro, oscuro y texto grande (Hoy, ejemplo resuelto, resumen, Progreso, Ajustes, Rescate) | `SesionDiariaUITests` |
| Avisos del compilador | ✅ 0 (Debug, tests y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Recorrido con capturas (`RecorridoParte2UITests`) y arranque en frío **0,86 s** de mediana (0,85–0,97) | [docs/capturas/fase05e2/](docs/capturas/fase05e2/) |

## Pendiente (05E parte 2)
1. **Arranque**: 0,86 s en frío en el iPhone; cumple < 1,5 s, pero no el objetivo de ≤ 0,7 s de §1b.7.
2. **Datos de la dirección**: verbos irregulares, 70 palabras ambiguas con contexto, predicativo y complemento del nombre, 24 tarjetas de teoría.
3. **Captura del icono en la pantalla de inicio del iPhone**: no se obtuvo (al pulsar Inicio, el iPhone volvió a otra app abierta y esa captura se descartó por privacidad).
4. Decisiones para la dirección: ver el informe (misiones sin interfaz, estado «descanso» de los personajes sin pantalla, ojos y boca de Cuarto en papel).

## Fase 05E parte 1 — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Auditoría real | ✅ Inventario, cobertura del mapa (0 completas, 48 parciales, 63 vacías), enseñanza y 20 ítems revisados | [docs/AUDITORIA_05E.md](docs/AUDITORIA_05E.md) |
| Cobertura del examen real | ✅ La app entrena el **33,1 %** de las 139 preguntas (sí + parcial: 63,3 %) | `tribunal/equivalencias.json`, D-097 |
| Mapa curricular en la app | ✅ 21 bloques, 111 competencias del mapa, ids conservados | D-091, [docs/MAPA_CURRICULAR_A1.md](docs/MAPA_CURRICULAR_A1.md) |
| Calibración «nivel examen» | ✅ 67 anclas; 39 reproducidas en el nivel 4 (1000 semillas cada una) | `calibracion/anclas.json`, `AnclasTests`, D-096 |
| Palabras ambiguas | ✅ 70 fuera de los generadores sin contexto | D-092 |
| Gramática natural (D-090) | ✅ Test de propiedades por regla y nivel | `GramaticaCompatibilidadTests` |
| LEN.SIN, LEN.VER y LEN.LIT | ✅ 37 plantillas aprobadas, 0 en borrador | D-093–D-095 |
| Progreso con texto grande y base literaria | ✅ | D-097, D-094 |
| Tests unitarios + UI | ✅ 219 en verde (202 unitarios y 17 de interfaz) y 2 omitidos a propósito, en una sola ejecución | `** TEST SUCCEEDED **` |
| Cobertura | ✅ Core **95,8 %** (generadores 94,9 %, `Core/Modos` 97,9 %) · Features 87,5 % · App 83,2 % | `xccov` |
| Auditoría de accesibilidad | ✅ Sin incidencias (también en el iPhone) | Tests de UI |
| Avisos del compilador | ✅ 0 (Debug, tests, iPhone y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada; una ronda real de LEN.SIN, LEN.VER y LEN.LIT; arranque en frío **0,87 s** (0,81–0,92) | `RondasLenguaUITests`, `RendimientoUITests` en el dispositivo |
| Catálogo de preguntas (Release) | **≥ 230 813** (LEN 76 289 · MAT 154 524) | `CatalogoPreguntas` |

## Pendiente
1. **Decisiones para la dirección**: ver el informe de la 05E parte 1 (sintaxis en el nivel 4, ecuaciones del examen, 33 tarjetas de teoría, plantillas en borrador de MAT.DIV, MAT.EST y MAT.PRO, frases con contexto de las 70 palabras ambiguas).
2. Arranque 0,87 s frente a 0,67 s: generar bajo demanda las variantes de las plantillas (mejora propuesta).
3. **Cuenta de Apple:** Personal Team hasta que el propietario active la membresía de pago (antes de la Fase 06). Los perfiles caducan cada 7 días.
4. Runtime de iOS 17 en el simulador: Fase 07 (D-008).

## Recuperación — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Lote 02 terminado | ✅ Las 38 plantillas superan los tests de propiedades; léxico con 0 discrepancias | D-077, TESTING §12 |
| Verificación conjunta 05D + lote 02 | ✅ Suite completa, archive Release sin avisos, arranque y recorrido en el iPhone | D-077, TESTING §11–12 |
| Integración (6 fusiones en orden) | ✅ Compilación y tests unitarios en verde tras cada fusión (con 2 commits de ajuste) | DECISIONES «Renumeración de la recuperación» |
| Textos base, gramática con compatibilidad, frases y base literaria | ✅ | D-085–D-089 |
| Tests unitarios + UI | ✅ 189 unitarios (41 suites) y 17 de interfaz (1 omitido a propósito, solo para Instruments), en verde | TESTING §13 |
| Cobertura | ✅ Core **95,3 %** (generadores 93,6 %, `Core/Modos` 98,1 %) · Features 87,6 % · App 83,2 % | `xccov` |
| Auditoría de accesibilidad | ✅ Sin incidencias, también en las pantallas nuevas (texto base desplegado, plegado y corregido) | Tests de UI |
| Avisos del compilador | ✅ 0 (Debug desde cero en el iPhone y archive Release) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada con todo integrado; arranque en frío **0,67 s** de media (0,63–0,71); recorrido completo (bienvenida → … → Ajustes, comprensión y frases) en verde | `xcodebuild test` en el dispositivo |
| Catálogo de preguntas (Release) | **≥ 146 933** preguntas distintas: LEN 3849 (LEN.ORT 3800, LEN.LEX 30, LEN.COM 19) y MAT 143 084 | `CatalogoPreguntas` |

## Pendiente (recuperación, histórico)
1. **Decisiones para la dirección** (informe de la recuperación; resueltas en la 05E salvo la redacción de frases con contexto): palabras del léxico que sin tilde son otra palabra válida (`colocarTilde` no da contexto), oraciones forzadas de la gramática generativa, «5 %» partido en dos líneas en la cabecera de Lengua de Progreso con texto grande, y la correspondencia entre las competencias del Tribunal y las del catálogo (25 propuestas no existen con ese nombre).
2. Revisar las 28 competencias que propone la matriz en el lote de contenido correspondiente (no se añaden todavía). El lote 03a resolvió 5 de las 33 iniciales.
3. **Cuenta de Apple:** Personal Team hasta que el propietario active la membresía de pago (antes de la Fase 06). Los perfiles caducan cada 7 días.
4. Runtime de iOS 17 en el simulador: Fase 07 (D-008).
5. Ramas temporales locales `wip/seccion4` y `wip/seccion4b` (solo en este Mac, no subidas): copias de trabajo de la recuperación, sin uso.

## Fase 05D — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Camino, Supervivencia, Rescate, diagnóstico y plan, Progreso, ajustes, sonido y recordatorio | ✅ | D-069–D-074, UX_UI §4.12 |
| Tests unitarios | ✅ 173 (37 suites), en verde en 4 ejecuciones | `xcodebuild test` |
| Tests de interfaz nuevos (5) | ✅ Los 5 en verde en la suite completa del 24/11 | `ModosUITests` |
| Tests de interfaz anteriores (9) | ✅ Cada uno ha pasado tras las correcciones, pero no todos en la misma ejecución. La última suite completa se cortó porque el Mac entró en reposo (batería) | TESTING §11 |
| Auditoría de accesibilidad | ✅ Sin incidencias en las pantallas nuevas. El contraste se audita en una pasada aparte (D-075) | Tests de UI |
| Cobertura | ✅ Core **96,2 %** (`Core/Modos` 98,0 %) · App 82,1 % · Features 73,3 % (ejecución cortada) | `xccov` |
| Avisos del compilador | ✅ 0 (app y tests, tras corregir 3) | logs |
| iPhone físico | ✅ Instalada y abierta (Debug) | `devicectl` |
| Archive Release y arranque medido en el iPhone | ✅ En la recuperación (D-077) | `xcodebuild archive`, `RendimientoUITests` |
| Capturas | Omitidas por decisión del propietario | — |

## Pendiente (05D, histórico)
Resuelto en la recuperación: suite completa en verde, archive Release, arranque medido en el iPhone y `testCaminoNodoYPruebaDeNivel` en verde.

## Fase 05C — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Plan de contenidos (anexo A) | ✅ | [docs/PLAN_CONTENIDOS.md](docs/PLAN_CONTENIDOS.md) |
| Matriz de exámenes | ✅ 7 cuadernillos, 139 preguntas; condiciones de reutilización y textos protegidos señalados | [MATRIZ.md](docs/examenes/MATRIZ.md), [FUENTES.md](docs/examenes/FUENTES.md), D-067 |
| Estilo Rubber Hose, Fredoka y personajes | ✅ AA comprobado (ajustes registrados) | UX_UI §4, D-059, D-060 |
| Avatares del propietario | ✅ 6, migración `id % 6` guardada | D-061 |
| Generadores, dificultad 1–6, léxico, gramática y catálogo | ✅ 16 tipos y 23 plantillas de prueba (borrador) | D-062–D-066 |
| Tests unitarios + UI | ✅ 152 unitarios (33 suites) y 9 de UI, 0 fallos | `** TEST SUCCEEDED **` |
| Auditoría de accesibilidad | ✅ Sin incidencias nuevas | `RondaUITests`, `PilotoUITests` |
| Cobertura | ✅ Core **96,2 %** (generadores 95,2 %) · Features 83,4 % | `xccov` |
| Avisos del compilador | ✅ 0 | logs |
| Rendimiento | ✅ Arranque en el iPhone 0,70 s; 0 tirones en las 3 medidas de fluidez en el dispositivo; ronda de 8 ítems en < 50 ms | [TESTING.md §10](TESTING.md) |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada y medida | `xcodebuild test` en el dispositivo |
| Capturas | ✅ [docs/capturas/fase05c](docs/capturas/fase05c/) (48 + HOJA.png: claro, oscuro, AX5) | `scripts/capturas.sh … 05c` |
| Catálogo de preguntas | Release **59** (contenido aprobado); Debug **≥ 55 943** con las plantillas de prueba | `CatalogoPreguntas` |

## Pendiente (05C, histórico)
Las competencias propuestas por la matriz y la cuenta de Apple siguen en el «Pendiente» de arriba. Los «pendientes con Mac» de las ramas de datos (literatura, lote 03a, lote 02b y Tribunal) se resolvieron en la recuperación (D-085–D-089).

## Fase 05B — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Misión premium y dirección C "Laboratorio táctil" | ✅ Documento vinculante enlazado desde CLAUDE.md | [docs/MISION_PREMIUM.md](docs/MISION_PREMIUM.md), D-053 |
| Sistema de diseño v2 | ✅ Colores AA (ajustes registrados), radios 16/10/4, sin sombras, un panel tintado por pantalla, animaciones ≤ 0,35 s con fundido en Reducir movimiento | [UX_UI.md §4](UX_UI.md), D-054 |
| Personajes Tilde y Cuarto | ✅ `Shape`, 6 estados con disparadores reales, ≤ 64 pt, ocultos a VoiceOver, `RepresentacionPersonaje` (.vectorial / .ilustracion) | UX_UI §4.9–4.10, D-056 |
| 12 avatares | ✅ Bienvenida, Perfil, cabecera de Hoy; persistidos en SwiftData | UX_UI §4.11, D-057 |
| Mecánicas `colocarTilde` y `fraccionBarras` | ✅ Payload, validador, evaluador, errores y corrección con solución | `PilotoTests` |
| Piloto: Hoy rediseñado, rondas de Lengua y Matemáticas, misión completable | ✅ | `PilotoUITests` |
| Contenido (anexos 1–4) | ✅ Pasa el validador sin cambios. Release: 50 ítems y 5 tarjetas LEN.ORT, 9 ítems y 2 tarjetas MAT.NUM | [CONTENIDOS.md](CONTENIDOS.md) |
| Tests unitarios + UI (iPhone 16, iOS 27.2) | ✅ 130 tests unitarios en 27 suites y 10 de UI (1 omitido a propósito: solo para xctrace), 0 fallos | `** TEST SUCCEEDED **` |
| Persistencia tras cerrar y reabrir | ✅ | `testBienvenidaYProgresoTrasCerrarYReabrir` |
| Auditoría de accesibilidad | ✅ 0 incidencias; excepciones acotadas de D-048 | `CasoUI.auditar` |
| Cobertura | ✅ Core **97,1 %** (2 521 / 2 597) · Features 87,2 % (6 077 / 6 969) | `xccov` |
| Avisos del compilador | ✅ 0 | logs |
| Rendimiento | ✅ Arranque en el dispositivo: 0,60 s; dividir la barra, 0 tirones. Simulador: 0,58–0,76 s desde el inicio del proceso | [TESTING.md §9](TESTING.md) |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada y abierta | `devicectl` |
| Capturas | ✅ [docs/capturas/fase05b](docs/capturas/fase05b/) (37 + HOJA.png: claro, oscuro, AX5) | `scripts/capturas.sh … 05b` |

## Pendiente (05B)
1. En el dispositivo, las medidas de fluidez de colorear y colocarTilde no localizaron `celda_8` ni `letra_7`. Se revisan en la 05C. Dividir la barra sí se midió: 0 tirones.
2. **Cuenta de Apple:** Personal Team hasta que el propietario active la membresía de pago (antes de la Fase 06). Los perfiles caducan cada 7 días.
3. Runtime de iOS 17 en el simulador: Fase 07 (D-008).

## Fase 05A.1 — Resultado

| Verificación | Resultado | Evidencia |
|---|---|---|
| Pulido visual (A1–A8) | ✅ Margen inferior en Hoy, "No es correcto" con "Continuar" del color del área, fichas de 52 pt y mecánica repartida, recompensas (pulso, vuelo de XP, hitos de combo, XP animado), símbolo por bloque, globo de la racha, "Otra ronda" del área predominante y segmentar mejorado | [UX_UI.md](UX_UI.md), D-049–D-051 |
| Lote 01 · LEN.ORT | ✅ 5 competencias, 38 ítems y 5 tarjetas; pasa el validador sin cambios; Ortografía exprés lo usa | [CONTENIDOS.md §5](CONTENIDOS.md), D-052 |
| Release carga exactamente 38 ítems y 5 tarjetas de LEN.ORT y ningún borrador | ✅ | `releaseNoCargaBorradores` |
| Revisión visual de los 38 ítems en su mecánica | ✅ | capturas del conjunto `lote01` |
| Tests unitarios + UI (iPhone 16, iOS 27.2) | ✅ 109 tests unitarios (Swift Testing) y 2 de UI, 0 fallos | `xcodebuild test` → `** TEST SUCCEEDED **` |
| Auditoría de accesibilidad | ✅ 0 incidencias; 3 excepciones acotadas y justificadas (D-048) | `RondaUITests` |
| Cobertura | ✅ Core **97,2 %** · Features 86,3 % · App 91,9 % | `xccov` |
| Avisos del compilador | ✅ 0 (tests y archive) | logs |
| Archive Release | ✅ `** ARCHIVE SUCCEEDED **`, **no subido** | `xcodebuild archive` |
| iPhone físico | ✅ Instalada y abierta (`com.educulter.dev`) | `devicectl` |
| Capturas | ✅ [docs/capturas/fase05a1](docs/capturas/fase05a1/) + HOJA.png | `scripts/capturas.sh … 05a1` |

## Pendiente (05A.1, histórico)
1. **Observaciones de contenido del lote 01** para la dirección (no se ha cambiado nada): LEN.ORT.HIA.0003 («reloj» como aguda en -z), LEN.ORT.DIA.0003 (ambigüedad él/mí) y LEN.ORT.DIA.0008 (terminología «adjetivo posesivo»). Detalle en el informe de la 05A.1.
2. **Cuenta de Apple:** Personal Team hasta que el propietario active la membresía de pago (antes de la Fase 06). Los perfiles caducan cada 7 días.
3. Runtime de iOS 17 en el simulador: Fase 07 (D-008).
