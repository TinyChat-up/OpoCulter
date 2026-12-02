# EduCulter A1 · Primera puesta en marcha en Xcode

## Antes de conectar el Mac
Desde la raíz de la rama `codex/entrenamiento-a1-v1`:

```sh
python3 scripts/verificar_candidata_a1.py
```

Comprueba JSON, contenido oficial y derechos, consistencia del recuento fijo y vínculos de los retos de transferencia. No compila ni sustituye las pruebas Swift. El recuento de las plantillas sigue siendo estimado; Xcode comprueba su caché. El único aviso conocido del validador del Tribunal es el mapeo de competencias propuesto: no publicitar cobertura total inferida de ese indicador.

## Primer día con Mac, sin necesitar el iPhone
1. Descarga o abre la rama de [la PR #1](https://github.com/TinyChat-up/OpoCulter/pull/1). Selecciona el esquema **Educulter** en `Educulter.xcodeproj`. Espera a que Xcode resuelva los paquetes.
2. En **Product > Destination**, elige un simulador iOS instalado. Ejecuta desde Terminal, ajustando el nombre a un simulador listado por `xcrun simctl list devices available`:
   ```sh
   python3 scripts/verificar_candidata_a1.py --simulador 'platform=iOS Simulator,name=iPhone 16'
   ```
   El comando pide pruebas, no archiva, firma para distribución, compra ni publica. Si falla, guarda el error concreto. No relajes las pruebas de variedad o accesibilidad para obtener un resultado verde.
3. Smoke manual: instalación limpia → saltar diagnóstico → **Hoy** → empezar una ronda corta sin configurar nada → responder → seguir o terminar. Abre las opciones y comprueba que conservan las preferencias. Desde el resumen de una ronda relacionada, el reto escrito es opcional; también abre gratis desde **Tribunal**. La solución no se muestra antes de pedirla y volver no debe perder el resumen. Repetir con texto grande, modo oscuro y, cuando haya dispositivo, VoiceOver.
4. Si hay pases y se entiende el recorrido, fusionar la candidata de forma deliberada. Si falla algo, arreglar primero y registrar qué se comprobó.

## Prueba local de monetización, sin cobrar ni necesitar un iPhone

- `Educulter.storekit` está asociado al esquema para ejecutar localmente. Desde **Tribunal**, abre la muestra gratis; un simulacro de pago debe abrir el bloqueo, no revelar su PDF ni iniciar una compra. Pulsa **Ver Premium** y comprueba que solo hay un desbloqueo y que el precio viene de la tienda local.
- Cancela una vez: no se abren funciones. Completa la compra de prueba: se abren el simulacro, la impresión y la corrección; no aparecen anuncios. Cierra y vuelve a abrir para comprobar el derecho; usa **Debug > StoreKit > Manage Transactions** para validar el reembolso y «Restaurar compras» con una compra de prueba vigente. Repite con la tienda no disponible: se mantiene accesible el aprendizaje gratuito y no aparece un precio inventado.
- Para reproducir la publicidad sin esperar dos días, añade en **Product > Scheme > Edit Scheme > Run > Arguments**: `-enMemoria -avatar 0 -gratis -diaUso 3 -rondasAnuncio 1 -sinAvisoRecordatorio`. Usa un simulador conectado. Completa UMP si es requerido. Comprueba que se lee la corrección y el resumen antes de que **Otra ronda** pueda abrir un anuncio de prueba. Pulsa **Terminar** desde otro resultado y comprueba que sale sin anuncio; repite desde la muestra del Tribunal y en Premium. Sin anuncio cargado o sin conexión, la práctica no espera. Retira los argumentos de prueba después; `-gratis` no permite comprobar una compra real ni local.
- En la compilación Release no existen las simulaciones de Debug. Nunca se introducen IDs de prueba de AdMob en Release. Verifica los límites con la batería automática y comprueba el botón de cierre del anuncio de prueba.
- Después de la prueba, abrir los cuatro PDFs desde sus entradas, imprimir a tamaño real y revisar al menos una página de cálculo y una de Lengua. Abrir aparte el documento oficial desde su enlace.

## Después: distribuciones distintas
- **Simulador local:** no es una beta distribuida. Sirve para validar compilación, navegación, archivos, compra ficticia y publicidad de prueba.
- **TestFlight interno:** comprobar cuenta/membresía de Apple Developer y registro de app. Usar Release sin anuncios en esta primera ronda. No configurar productos solo para probar la sesión diaria. [Añadir testers internos (Apple)](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/).
- **Beta externa / App Store:** comprobar política de privacidad y soporte accesibles, material de ficha, revisión correspondiente y, antes de cobrar, precio, acuerdo y producto no consumible en sandbox. [Preparar compras para el entorno de prueba (Apple)](https://developer.apple.com/help/app-review/before-submitting-for-review/configure-in-app-purchases/). No publicar datos de contacto sin acordar el correo de soporte.
