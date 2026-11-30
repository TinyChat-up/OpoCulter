# Registro de derechos

Origen, titularidad y base legal de todo lo que la app muestra (guideline 5.2 de Apple). Lo crea la Fase 05E (parte 2); la 05G lo completa y la fase 07 añade los textos. `scripts/comprobar_derechos.py` comprueba lo verificable y falla si algo no cumple; pasa también sobre el `.app` del archive.

## 1. Elementos gráficos y de marca (propios)

| Elemento | Origen | Derechos | Archivos |
|---|---|---|---|
| Icono y marca **v5** (cuadrícula de cuatro módulos) | Diseño original de la dirección, 26/11/2026; identidad inspirada en una referencia del propietario, sin reproducir ninguno de sus elementos. | Propios del proyecto. | `docs/arte/v5/icono.svg`, `icono_oscuro.svg`, `marca.svg`; `AppIcon`, `MarcaView` |
| Personajes **Tilde**, **Cuarto** y **Mimo** | Creados por el propietario con la generación de imágenes de OpenAI (ChatGPT) en 2026. Vectorizados y animados por la dirección el 25/11/2026; recoloreados con la paleta editorial el 26/11/2026. | Las condiciones de OpenAI asignan al usuario los derechos sobre el resultado. | `docs/arte/v3/tilde.svg`, `cuarto.svg`, `mimo.svg`; vistas en `Educulter/Features/Comun/Personajes/` |
| Avatares del usuario (6) | Ilustraciones del propietario (D-061). Provisionales hasta que entregue los 6 definitivos. | Propios del proyecto. | `Assets.xcassets/Avatares`, `Content/avatares.json` |
| Tipografía | Fuentes del sistema de Apple (SF Pro y New York), incluidas en iOS. No se empaqueta ninguna fuente. | Uso conforme a la licencia del SDK de Apple. | — |
| Iconos de la interfaz | SF Symbols de Apple, dibujados por el sistema. | Licencia de SF Symbols (uso en apps para plataformas de Apple). | — |
| Sonidos | Sintetizados por código en la app (senos con envolvente). | Propios del proyecto. | `SonidoSintetizado.swift` |
| Figuras y gráficos | Dibujados por código (cubos, áreas, barras, sectores). | Propios del proyecto. | `Features/Ronda/Mecanicas/` |

## Notas
- **Logo original descartado**: llevaba las siete estrellas de la bandera de la Comunidad de Madrid (4 + 3, Ley 2/1983). En una app comercial sugería una app oficial.
- **Icono «libro vivo» (v3) retirado** el 26/11/2026 al cambiar a la identidad sobria y editorial; lo sustituye la marca v5. Sus SVG se conservan en `docs/arte/v3/` como histórico.
- **Fredoka retirada** el 26/11/2026: la interfaz pasa a las fuentes del sistema.
- **Personajes sin parecido con personajes conocidos**: se comprobó que no reproducen ninguno. Son alubias con un brote de dos hojas, sin tallo largo ni flor.
- **Sin referencias a otras apps**: ni búhos, ni colores de terceros, ni tipografías ajenas.

## 2. Textos

| Tipo | Origen y autor | Base legal | Comprobación |
|---|---|---|---|
| Ítems, plantillas, tarjetas de teoría, errores, glosario y bancos de frases | Redacción original de la dirección y de Claude Code (359 ítems y fichas con `procedencia.tipo = original`, `licencia = propia`). | Propios del proyecto. | `procedencia` de cada archivo; validador de contenido |
| Textos de lectura propios (TXT.ORI.*) | Redacción original de la dirección. | Propios. | `textos.json` |
| Simulacros escritos (SIM.DEMO.01 y SIM.OR.01–03) | Originales de Educulter (`procedencia: original_educulter`). | Propios. | SHA-256 de cada archivo en `Catalogo-tribunal.json` |
| Catálogo de literatura (142 autores) | Nombres, fechas, movimientos y títulos de obras. | Son datos, no obras: no hay texto de los autores. | `fragmentosPermitidos` solo en autores muertos antes de 1946 (50) |
| Exámenes oficiales (7 cuadernillos, 139 preguntas) | Comunidad de Madrid, prueba común de Maestros (2017–2026). | Condiciones de reutilización de comunidad.madrid: literal, con fuente, fecha de extracción y aviso de no patrocinio (`docs/examenes/FUENTES.md` §2). | SHA-256 de los 10 PDF (completos en FUENTES.md); 94 enunciados literales y 45 con su diferencia registrada (`CORRECCIONES_OCR.md`) |

### Textos literarios que se muestran (todos de autores fallecidos antes de 1946)

| Dónde | Texto | Autor | Fallecimiento | Base legal |
|---|---|---|---|---|
| Lectura y LEN.COM.TEMA.0002 | Rima XXI | Gustavo Adolfo Bécquer | 1870 | Dominio público |
| Lectura, LEN.COM.TEMA.0003 y LEN.COM.INFER.0002 | *Campos de Castilla*, «Proverbios y cantares», XXIX | Antonio Machado | 1939 | Dominio público (80 años: desde el 1/1/2020) |
| Tribunal 2017 O | *El monte de las ánimas* (fragmento) | Gustavo Adolfo Bécquer | 1870 | Dominio público |
| Tribunal 2022 O | *La venganza de Don Mendo* (fragmento) | Pedro Muñoz Seca | 1936 | Dominio público (desde el 1/1/2017) |
| Tribunal 2024 O | Soneto «Desmayarse, atreverse, estar furioso…» | Lope de Vega | 1635 | Dominio público |
| Tribunal 2026 O | *Don Quijote*, II, cap. LVIII (fragmento) | Miguel de Cervantes | 1616 | Dominio público |
| Tribunal 2026 A | «Canción de jinete» | Federico García Lorca | 1936 | Dominio público (desde el 1/1/2017) |

Plazo en España: 70 años tras la muerte; 80 para los autores fallecidos antes del 7/12/1987 (disposición transitoria de la Ley de Propiedad Intelectual). El script falla si un texto mostrado es de un autor fallecido en 1946 o después, o si no tiene el año anotado.

### Textos protegidos: solo la referencia

| Examen | Texto | Autor (fallecimiento) | En la app |
|---|---|---|---|
| 2019 O | *La voz a ti debida* | Pedro Salinas (1951), protegido hasta el 31/12/2031 | Sin texto: «consúltese en el PDF oficial» con la fuente. Las citas de los enunciados se sustituyen (CORRECCIONES_OCR.md §5) |
| 2019 A | *Nada* (fragmento) | Carmen Laforet (2004), protegido hasta el 31/12/2074 | Igual |

Fase 07: se quitaron dos citas breves del poema de Salinas («si me llamaras») de las soluciones modelo de 2019 O. El script busca frases de los dos textos en el contenido y en el `.app` del archive.

## 3. Adaptaciones

Ningún texto de la app adapta obras ajenas (revisado en la fase 07: búsqueda de «adaptado de», «adaptación de», «basado en» y procedencias distintas de `original` y `dominioPublico`).
