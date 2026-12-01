# Revisor de preguntas

Diagnostica la calidad de las preguntas de la app (encargo SINMAC §1). **Solo diagnostica:** no cambia plantillas, generadores ni contenido. La dirección decide qué se corrige al leer el informe.

## Un solo comando

```sh
python3 tools/revisor/revisar.py --exportar   # regenera el volcado con el motor real y revisa
python3 tools/revisor/comprobar.py            # regla de bloqueo (sale con 1 si falla)
python3 -m unittest discover -s tools/revisor/tests   # tests del propio revisor
```

`revisar.py` sin `--exportar` reutiliza `docs/revision/items.jsonl` si ya existe.

## Cómo se obtiene el volcado (camino seguido: Linux)

El motor de contenido (los generadores) **compila en Linux**: `tools/revisor/exportar.sh` toma de `Educulter/Core` los 75 archivos que solo usan Foundation (excluye los que importan SwiftUI, SwiftData, StoreKit, UIKit, AdMob, UMP, ATT, Network, CryptoKit u Observation), los compila con `swiftc` junto a `tools/revisor/swift/main.swift` y ejecuta el exportador. No hace falta Xcode ni tocar el proyecto.

- **Cadena de Swift en Linux:** Swift 6.0.3 para Ubuntu 24.04 de swift.org, descomprimida en `/opt/swiftdl` (el script la busca ahí si `swiftc` no está en el `PATH`; también se puede pasar `SWIFTC=/ruta/swiftc`). En el Mac usa el `swiftc` de Xcode.
- **Un ajuste solo en la copia de compilación:** el comprobador de tipos de Swift 6.0 en Linux no resuelve a tiempo un diccionario literal de `GeneradoresGramatica.swift` (línea ~404). El script copia los fuentes a `tools/revisor/.build/src` y, solo allí, le añade el tipo explícito (`as [String: String]`). No cambia el resultado ni el código de la app.
- **Determinismo:** dos ejecuciones dan el mismo volcado byte a byte (comprobado con 10 semillas). Las semillas y el barajado usan `GeneradorConSemilla` (FNV-1a + generador propio), igual que en el iPhone.
- **Tiempo:** unos 4 minutos de compilación (se reutiliza mientras no cambien los fuentes) y unos 4 minutos de exportación.

Salidas del exportador (grandes, no se suben: `.gitignore`):

| Archivo | Contenido |
|---|---|
| `docs/revision/items.jsonl` | Una pregunta por línea: 200 semillas × 6 niveles de cada plantilla (aprobadas y en borrador, con su estado) con `MotorGeneradores.ajustada`, y los ítems estáticos. Cada línea lleva plantilla, tipo, competencia, nivel, peldaño, semilla, mecánica (patrón de juego), estado, complejidad del generador y el ítem tal cual lo ve la app (enunciado, payload con opciones y correcta, errores habituales con su id de error típico, pistas, explicación y pasos del ejemplo resuelto). |
| `docs/revision/sesiones.jsonl` | 108 sesiones diarias simuladas con el constructor real (`ConstructorSesion` + `PlanEstudio`): 12 semillas × 3 focos × 3 duraciones, usuario nuevo (sin repasos ni remedios), plan rotado para variar la competencia en curso, política de Release. |
| `docs/revision/espacios.json` | Tamaño del espacio de cada plantilla de banco fijo por nivel (`enumerar`, hasta 20 000 claves). |

## Qué revisa

Los criterios A–F del encargo, con los umbrales de `umbrales.json` (los de la dirección y, donde el encargo no da cifra, los técnicos, marcados con su origen):

- **A. Validez:** una sola correcta (también por valor: «0,5» y «1/2»; piezas o fichas iguales que hacen ambigua la respuesta); enunciado completo (marcadores sin rellenar, cortes, «¿», «¡», coma decimal); cada distractor con un error típico que exista en `errores.json`; errores que no usa ninguna plantilla.
- **B. Repeticiones:** duplicados exactos dentro de la plantilla y entre plantillas; casi duplicados por esqueleto (números → N, nombres → NOMBRE, palabras de los bancos y lo citado entre «» → P) por plantilla y nivel; en los bancos fijos, cobertura del banco; respuesta correcta más repetida; posición de la correcta; entrada de banco repetida en una ronda simulada de 10 (semillas seguidas sin repetir clave, como `MotorGeneradores.variantes`).
- **C. Utilidad:** competencia en `equivalencias.json`; pistas superficiales en la elección (la correcta es la más larga, la única con otro formato, o la única que comparte palabras con el enunciado); nivel 4 frente a las preguntas oficiales de su competencia (tarea y tamaño de los números).
- **D. Progresión:** medida simple por nivel (pasos u operaciones, cifras, decimales, fracciones, longitud del enunciado y número de opciones o piezas), no decreciente del 1 al 6 con subida real. En los bancos fijos manda la complejidad del generador (regla de D-063 y D-140); la otra medida informa.
- **E. Andamiaje:** 5 peldaños por competencia del Camino; ejemplo resuelto con porqués en el peldaño 1; pistas graduadas y sin la respuesta literal; retirada de ayudas por peldaño; cada mensaje de error con su error típico; pista o mensaje para el reintento (contrato de intento).
- **F. Gamificación:** tiempo estimado (lectura a 200 palabras por minuto + 8 s por paso u operación + 2 s por pieza + 4 s), variedad en las sesiones simuladas (máx. 3 seguidos del mismo esqueleto y 5 del mismo patrón) y mensaje para cada opción.

Cada plantilla toma el peor color de sus criterios. Los ítems estáticos se revisan agrupados por competencia (`estático:<competencia>`); no cuentan para el comprobador.

## Salidas

- `docs/revision/REVISOR_INFORME.md`: resumen en lenguaje sencillo, los 10 problemas más importantes, problemas globales, andamiaje por competencia, nivel 4 frente al examen, tabla por plantilla y un ejemplo real de cada problema.
- `docs/revision/revisor.json`: lo mismo para máquinas (lo lee `comprobar.py`).
- `docs/revision/MUESTRA_HUMANA.md`: 6 ítems por plantilla (uno por nivel) con respuesta, distractores, error típico, pistas, ejemplo y explicación.

## Regla de bloqueo y flujo del Mac

Una plantilla en rojo no puede estar «aprobada». `comprobar.py` falla si alguna plantilla aprobada sale en rojo, si falta alguna en el informe o si el informe es de otra versión de las plantillas.

Línea para el flujo del Mac, antes de cada fusión (junto a `xcodebuild test` y el archive):

```sh
python3 tools/revisor/revisar.py --exportar && python3 tools/revisor/comprobar.py
```

Mientras la dirección no decida sobre el informe actual, el comprobador **falla** (ver el resumen del informe).
