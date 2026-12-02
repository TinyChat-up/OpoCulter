# Biblioteca visual de Educulter

**Estado: sin compilar.** Desarrollada en Linux, sin Xcode ni SDK de iOS. Los tests de `EduculterTests/Visual` quedan pendientes de ejecución con el esquema `Educulter` en el simulador iPhone 16.

`IDVisual` contiene los identificadores estables. `SolicitudVisual` lee un objeto JSON con `id`, `dibujo` (caso de `DibujoVisual` y parámetros) y `mostrarCotas` opcional. Un identificador desconocido, un caso incompatible o un parámetro fuera del dominio produce un error recuperable. La vista también protege la construcción directa desde Swift.

```json
{"id":"fraccion.tira","dibujo":{"tira":{"anchos":[1,1,1,1],"tramadas":[0,1,2]}},"mostrarCotas":false}
```

Pasar `solicitud.dibujo` y `solicitud.mostrarCotas` a `DibujoVisualView`. Para la fase de solo texto, el ejercicio omite la vista. Mantener la solución y el criterio de corrección fuera de los parámetros del dibujo. Las cotas retiradas se omiten también en VoiceOver. Si una escena sirve para adivinar un objeto por su aspecto, su descripción accesible debe estar acordada con el objetivo del ejercicio.

Activar `permitePasos` para desplazar piezas o revelar el reverso. Con Reducir movimiento se muestra el nuevo estado inmediatamente. Para palabras, fichas de urna, piezas y puertos, `alTocar` devuelve el ID y `seleccionadas` indica el estado bajo control del ejercicio. Los controles son botones de al menos 44 × 44 pt. En geometría y urna los botones identifican las regiones del dibujo y se presentan debajo del lienzo. Las tramas, rótulos y bordes usan la paleta v5 del proyecto y permiten leer diferencias de estado sin distinguir colores.

| ID | Parámetros | Fichas A1 | Estado |
|---|---|---|---|
| `numero.base-diez` | Placas, barras y unidades, de 0 a 9 por tipo. | M01 | Sin compilar |
| `fraccion.tira` | Pesos de las anchuras e índices tramados desde 0. | M06, M07 | Sin compilar |
| `fraccion.rectangulo` | Pesos de anchuras y alturas e índices tramados por filas desde 0. | M06, M07 | Sin compilar |
| `fraccion.centesimas` | Índices tramados de la cuadrícula 10 × 10. | M01, M08 | Sin compilar |
| `numero.reparto` | Cantidad por caja y fichas fuera de las cajas. | M04, M05 | Sin compilar |
| `geometria.compuesta` | Malla entera, polígonos, tramas, huecos poligonales o circulares, traslados por pieza y cotas entre nodos. Vértices por orden perimetral. El eje vertical crece hacia abajo. Cada hueco debe quedar dentro de una sola pieza. Un hueco circular recibe un vértice (el centro) y el radio. | M14, M15 | Sin compilar |
| `solido.capas` | Filas, columnas y altura en cubos de cada pila, en orden por filas. | M18, M19 | Sin compilar |
| `solido.prisma` | Ancho, fondo, alto y unidad. Las tres longitudes admiten hasta tres decimales. | M19 | Sin compilar |
| `solido.cilindro` | Radio, altura y unidad. Las longitudes admiten hasta tres decimales. | M19 | Sin compilar |
| `solido.red-cubo` | Redes precalculadas `cruz`, `escalera`, `fila`, `rectangulo`. | M18 | Sin compilar |
| `datos.barras` | Serie ordenada de rótulos y cantidades enteras. | M20, M21 | Sin compilar |
| `datos.sectores` | Serie ordenada de rótulos y cantidades enteras positivas. | M20 | Sin compilar |
| `datos.lineas` | Serie ordenada de rótulos y cantidades enteras. | M20 | Sin compilar |
| `datos.pictograma` | Serie y escala entera de cada marca. La escala debe dividir cada cantidad. | M20 | Sin compilar |
| `datos.recuento` | Serie de rótulos y cantidades de 0 a 30. Marcas agrupadas de cinco. | M20, M21 | Sin compilar |
| `probabilidad.urna` | Hasta 12 fichas con ID, rótulo y trama. | M22 | Sin compilar |
| `probabilidad.dado` | Cara de 1 a 6. | M22 | Sin compilar |
| `probabilidad.ruleta` | De 4 a 10 sectores iguales e índices tramados desde 0. | M22 | Sin compilar |
| `probabilidad.carta-espanola` | Palo y rango de 1 a 7 o de 10 a 12. Símbolos geométricos originales. | M22 | Sin compilar |
| `medida.recta` | Extremos enteros y posiciones marcadas. | M02, M06 | Sin compilar |
| `medida.termometro` | Extremos enteros y altura del relleno. | M02 | Sin compilar |
| `medida.cartesiano` | Alcance entero común y puntos ordenados. | M17 | Sin compilar |
| `medida.reloj` | Hora de 0 a 23 y minuto de 0 a 59. Esfera de doce horas. | M12 | Sin compilar |
| `medida.cronologia` | Extremos cronológicos y lista de hitos con rótulo y año. | L18, M12 | Sin compilar |
| `geometria.angulo` | Amplitud entera entre 0° y 180° e indicación de transportador. | M13 | Sin compilar |
| `geometria.circunferencia` | Radio y visibilidad de los segmentos de radio, diámetro y cuerda. | M14 | Sin compilar |
| `geometria.pitagoras` | Medidas de ambos catetos y unidad. Cuadrado construido sobre cada lado. | M16 | Sin compilar |
| `medida.dinero` | Lista de importes en céntimos. Fichas rectangulares genéricas. | M12, M23 | Sin compilar |
| `lengua.silabas` | Sílabas con ID y tramas de marcado. | L05, L20 | Sin compilar |
| `lengua.vocales` | Bloques de vocales con ID y tramas de marcado. | L06 | Sin compilar |
| `lengua.rayos-x` | Palabras en orden, ID por palabra y hasta tres capas de subrayado. | L08, L09, L10, L14, L15, L16 | Sin compilar |
| `lengua.escena` | Objeto de catálogo y número opcional para la puerta. | L12, L17 | Sin compilar |
| `lengua.recuerdo` | Texto del anverso y reverso. | L13, L18 | Sin compilar |
| `lengua.pareja` | Texto y puerto identificado para emparejar. | L13, L18, M03 | Sin compilar |

Los dos previews de `GaleriaVisual` muestran todos los IDs, todas las escenas y las cuatro redes. La biblioteca queda disponible para integración posterior con las actividades.
