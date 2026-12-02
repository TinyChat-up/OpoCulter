# Monetización de EduCulter

La candidata de lanzamiento sustituye los planes mensual y anual de la fase 06. No se han registrado productos ni activado cobros o anuncios reales.

| Función | Gratis | Premium |
|---|---|---|
| Camino, sesión diaria, Rescate, juegos, teoría, Glosario y Supervivencia | Sí | Sí |
| Muestra del Tribunal: hacerla, corregirla o imprimirla | Sí | Sí |
| Tribunal completo: simulacros, convocatorias en modo examen y corrección | No | Sí |
| Anuncios | Ocasionales en práctica | Ninguno |

## Un desbloqueo, sin renovación

- Una compra no consumible de Apple: `com.educulter.app.premium.permanente` para el bundle estándar. Quita anuncios y abre el Tribunal completo. No hay período de prueba ni suscripciones a la venta en la candidata.
- El precio visible procede de StoreKit. El del archivo `Educulter.storekit` solo sirve para el simulador; **no es el precio de lanzamiento**.
- La pantalla ofrece «Restaurar compras». Solo concede acceso con una compra verificada. Un reembolso revoca el derecho; el aprendizaje gratuito y el progreso se conservan.
- Si no se puede cargar la tienda, sigue funcionando la parte gratuita. No hay pasarela externa ni flujo de compra desde una publicidad.

## Publicidad discreta

- No sale al responder ni al ver la corrección. Solo al tocar **Otra ronda** o su equivalente después del resumen. **Terminar** sale directamente y también cuenta esa ronda para el siguiente descanso.
- Dos primeros días naturales sin anuncios. A partir del tercero: al menos dos rondas completadas desde el último, diez minutos de separación y un máximo de dos al día. No se acumula deuda publicitaria.
- Nunca al abrir la app, en la bienvenida, en el diagnóstico, en correcciones o en el Tribunal (incluida la muestra). Premium no pide ni presenta anuncios.
- AdMob con UMP. Sin conexión, permisos suficientes o anuncio válido listo, no se espera ni se retrasa el siguiente ejercicio. Una presentación fallida no consume el cupo. Los cambios de privacidad invalidan los anuncios precargados.
- No se añaden banners, vidas a cambio de publicidad ni anuncios al abandonar la app. Antes de subir la frecuencia, medir rondas terminadas, vuelta al día siguiente e ingresos reales por usuario.

## Puertas de verificación

1. **Simulador local:** compra, cancelación, restauración, reembolso, aplicación gratis sin conexión; anuncio de prueba solo al repetir y nunca en Tribunal o con Premium. Ver [puesta en marcha](docs/beta/PUESTA_EN_MARCHA_XCODE.md).
2. **Beta interna de aprendizaje:** Release con IDs de AdMob pendientes, sin anuncios; no hace falta activar la compra para evaluar el aprendizaje.
3. **Cobro y revisión pública:** verificar membresía y acuerdo, fijar un precio comercial, completar StoreKit sandbox, IDs de AdMob de producción y configuración de privacidad, publicar soporte y privacidad y revisar los anuncios. Ver [pendientes del propietario](docs/legal/PENDIENTES_PROPIETARIO.md). Nada de esto se activa desde el archivo local.

Referencias: [directrices de Apple](https://developer.apple.com/app-store/review/guidelines/), [intersticiales de AdMob](https://developers.google.com/admob/ios/interstitial) y [consentimiento de Google UMP](https://developers.google.com/admob/ios/privacy).
