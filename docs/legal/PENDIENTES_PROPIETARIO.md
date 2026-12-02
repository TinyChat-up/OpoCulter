# Lo que tiene que hacer el propietario para cobrar y mostrar anuncios

> Fase 06. Nada de esto lo puede hacer Claude Code: son cuentas, contratos y datos bancarios a tu nombre.
> Hazlo en este orden. Cuando termines cada paso, díselo a la dirección. **No hace falta para seguir probando la app**: hasta entonces, Debug usa una tienda de prueba y anuncios de prueba, y Release no muestra ningún anuncio.

> **Estado al 29/11/2026 (fase 07): falta la membresía.** Al intentar exportar el archive para App Store Connect, Apple responde que el equipo «Alejandro Payá Varea» no tiene una membresía del programa válida para distribuir y que no hay cuenta de App Store Connect asociada. Sin ella no se puede subir nada a TestFlight. Empieza por el paso 1.

> **Orden para la candidata A1:** primero verifica la app localmente; después, si la cuenta está habilitada, una beta interna centrada en aprendizaje, sin probar cobros ni usar anuncios. Para la primera beta basta el registro de app del paso 4.1; no crees aún productos, no configures AdMob ni tramites los datos de cobro para realizar esa prueba. Las dos suscripciones descritas abajo son la configuración histórica de la fase 06, no una decisión comercial confirmada para el lanzamiento. Antes de registrar productos, decide si Tribunal y quitar anuncios serán compras separadas o parte de una suscripción. Los pasos de Apple e iOS están separados en [PUESTA_EN_MARCHA_XCODE.md](../beta/PUESTA_EN_MARCHA_XCODE.md).

## 1. Membresía de Apple Developer

1. Entra en <https://developer.apple.com/programs/enroll/> con tu Apple ID.
2. Elige inscribirte como **persona física** (o como empresa, si la tienes; necesitarás el número D-U-N-S).
3. Paga la cuota anual (99 USD, unos 99 € en España).
4. Espera el correo de confirmación (de unas horas a dos días).

## 2. Acuerdo de apps de pago, datos bancarios e impuestos

1. Entra en <https://appstoreconnect.apple.com> > **Negocio** (Business).
2. En **Acuerdos**, acepta el **Acuerdo de apps de pago** (Paid Apps Agreement).
3. En **Banca**, añade la cuenta donde quieres cobrar (titular, IBAN y SWIFT/BIC del banco).
4. En **Impuestos**, rellena los formularios:
   - **W-8BEN** de Estados Unidos (como residente en España, para no pagar la retención completa).
   - Los datos fiscales de España que pida (NIF y domicilio fiscal).
5. Espera a que el acuerdo pase a **Activo**. Sin eso, las suscripciones no se pueden probar en TestFlight ni vender.

## 3. Programa para pequeñas empresas (comisión del 15 %)

1. Con el acuerdo de pago activo, entra en <https://developer.apple.com/app-store/small-business-program/>.
2. Pulsa **Inscribirse** y rellena el formulario (declaras que facturas menos de 1 millón de dólares al año).
3. Apple te confirma la inscripción por correo. Desde entonces, la comisión es del 15 % en lugar del 30 %.

## 4. Registrar la app y, más adelante, configurar los productos aprobados

El identificador definitivo de la app es **`com.educulter.app`** (decidido en la fase 05L). Si al registrarlo Apple dice que está ocupado, usa el alternativo **`com.alejandropaya.educulter`**, avisa a la dirección y cambia también el prefijo de los dos productos (por ejemplo, `com.alejandropaya.educulter.premium.mensual`).

1. **Apps** > **+** > **Nueva app**.
   - Plataforma: iOS.
   - Nombre: el comercial que decida la dirección.
   - Idioma principal: Español (España).
   - Identificador del paquete: `com.educulter.app` (alternativo: `com.alejandropaya.educulter`). Si no aparece en la lista, créalo antes en <https://developer.apple.com/account/resources/identifiers> > **+** > App IDs > App, con ese mismo identificador.
   - SKU: `educulter-ios`.
2. Dentro de la app > **Suscripciones** > **Crear** un grupo de suscripción:
   - Nombre de referencia: `Premium`.
   - Nombre visible (es-ES): `Premium`.
3. En ese grupo, crea **dos** suscripciones autorrenovables con exactamente estos datos:

| Dato | Mensual | Anual |
|---|---|---|
| Nombre de referencia | Premium mensual | Premium anual |
| ID del producto | `com.educulter.app.premium.mensual` | `com.educulter.app.premium.anual` |
| Duración | 1 mes | 1 año |
| Precio (España) | 9,99 € | 49,99 € |
| Nivel en el grupo | 2 | 1 (el más alto) |
| Nombre visible (es-ES) | Premium mensual | Premium anual |
| Descripción (es-ES) | Simulacros, exámenes oficiales y sin anuncios. | Simulacros, exámenes oficiales y sin anuncios. |

4. En **cada una**: **Precios de suscripción** > **Ver todos los precios** > **Oferta introductoria**:
   - Tipo: **Gratis**.
   - Duración: **1 semana** (7 días).
   - Países: todos.
   - Apple solo deja usar la prueba una vez por grupo; no hay que configurar nada más.
5. Sube la captura de revisión de cada suscripción (la pantalla Premium: `docs/capturas/06/premium.png`).
6. **No envíes nada a revisión.** Ese paso lo autoriza la dirección (fase 08).

## 4 bis. TestFlight (fase 07): grupos de probadores

Con la app creada (solo paso 4.1) y una compilación apta para TestFlight. El acuerdo de pago se comprueba por separado cuando se vaya a probar o activar compras:

1. En la app > **TestFlight** > **Pruebas internas** > **+**: crea el grupo **Equipo** y añádete (y a quien vaya a probar contigo con acceso a App Store Connect).
2. **Pruebas externas** > **+**: crea el grupo **Opositores** (5–20 personas). Puedes añadirlos por correo o activar un **enlace público** con un límite de 20.
3. En **Información de prueba**, pega los textos de `docs/beta/TEXTOS_TESTFLIGHT.md` (descripción, qué probar y notas para la revisión) y tu correo de contacto.
4. Avisa a la dirección. Claude Code genera el archive, pasa `scripts/comprobar_archive.sh --testflight` y sube el build (versión 1.0, build 1) **solo a pruebas internas**. El grupo externo necesita una revisión breve de Apple de la beta: la autoriza la dirección.
5. A los probadores, mándales `docs/beta/GUIA_PROBADORES.md`.

## 5. Cuenta de AdMob

1. Entra en <https://admob.google.com> con una cuenta de Google y acepta las condiciones.
2. Rellena los datos de pago de AdMob (cuenta bancaria y datos fiscales para Google).
3. **Apps** > **Añadir app** > iOS. Si la app aún no está en el App Store, elige **No** («¿Está publicada?») y ponle el nombre comercial.
4. Copia el **ID de la app**: tiene la forma `ca-app-pub-1234567890123456~1234567890`.
5. **Bloques de anuncios** > **Añadir bloque** > **Intersticial**.
   - Nombre: `Fin de ronda`.
   - Copia el **ID del bloque**: tiene la forma `ca-app-pub-1234567890123456/1234567890`.
6. **Privacidad y mensajes** (Privacy & messaging):
   1. **RGPD** (Europa): crea un mensaje para la app, en español, y publícalo.
   2. **Mensaje explicativo de IDFA** (iOS): créalo y publícalo. Sale justo antes del permiso de seguimiento de Apple. El texto del permiso ya está en la app: «Solo lo usamos para que los anuncios de la versión gratuita te resulten más útiles. Si dices que no, la app funciona exactamente igual.»
7. En **Configuración de la app** > **app-ads.txt**, AdMob te pedirá una web. Apúntalo como pendiente para la fase 08 (va junto con la política de privacidad).

## 6. Dónde se pegan los identificadores reales

En el archivo `Config/Anuncios-Release.xcconfig` del proyecto. Hoy pone esto (el primero es un marcador de ceros porque el SDK de Google no admite la palabra «PENDIENTE» ahí):

```
ADMOB_APP_ID = ca-app-pub-0000000000000000~0000000000
ADMOB_INTERSTICIAL_ID = PENDIENTE
```

1. Sustituye las dos líneas por tus identificadores, así (con los tuyos):

```
ADMOB_APP_ID = ca-app-pub-1234567890123456~1234567890
ADMOB_INTERSTICIAL_ID = ca-app-pub-1234567890123456/1234567890
```

2. No pongas comillas ni espacios de más. No toques `Config/Anuncios-Debug.xcconfig`: Debug usa siempre los de prueba de Google.
3. Si lo prefieres, mándale los dos identificadores a la dirección y Claude Code los pega.
4. Mientras alguno siga pendiente (los ceros o `PENDIENTE`), tenga otro formato o sea de prueba, la versión de Release no muestra anuncios ni da error.

## 7. Antes de enviar a Apple: comprobación obligatoria

Antes de subir cualquier compilación a App Store Connect (TestFlight o revisión), Claude Code ejecuta `scripts/comprobar_archive.sh` sobre el archive de Release. Si dice «NO SE ENVÍA A APPLE», no se envía.

- [ ] **Bloqueante (D-161):** no se envía a Apple si el ID de AdMob es el marcador de ceros (`ca-app-pub-0000000000000000~0000000000`) o el intersticial es `PENDIENTE`.
- [ ] Bloqueante: el `.app` no lleva IDs de prueba de Google, ni `pendiente/`, ni el interruptor de Premium simulado, ni un `.storekit`.
- [ ] Bloqueante: el bundle ID es `com.educulter.app` (o el alternativo `com.alejandropaya.educulter`) y está `PrivacyInfo.xcprivacy`.
- [ ] Bloqueante (fase 07): la app enlaza la política de privacidad publicada (`https://tinychat-up.github.io/educulter-web/privacidad.html`) y la comprobación de derechos pasa.
- [ ] Bloqueante (fase 07): versión 1.0, nombre «Educulter», `ITSAppUsesNonExemptEncryption = NO`, icono y pantalla de arranque.
- **Modo TestFlight** (`--testflight`, fase 07): para la beta interna, los IDs de AdMob pendientes solo avisan (la beta va sin anuncios). Para la App Store siguen bloqueando.

## Otros pendientes para la fase 08

- **Política de privacidad y soporte (adelantado a la fase 07)**: las páginas están listas en `docs/web/` y la app ya enlaza `https://tinychat-up.github.io/educulter-web/privacidad.html`. Falta publicarlas (sección 8) y poner tu correo.
- **app-ads.txt**: en la fase 08, cuando haya ID de AdMob, se añade a la misma web.
- **Cuestionario de privacidad de App Store Connect**: la propuesta de respuestas está en `docs/legal/ETIQUETAS_PRIVACIDAD.md`.

## 8. Publicar la web de privacidad y soporte (3 pasos)

Las páginas ya están hechas en la carpeta `docs/web/` del proyecto (privacidad, soporte y portada). En este Mac no está la herramienta `gh` de GitHub, así que la publicación la haces tú en el navegador:

1. Entra en <https://github.com/new> con la cuenta **TinyChat-up**. Nombre del repositorio: **`educulter-web`**. Marca **Public** y pulsa **Create repository**.
2. En el repositorio nuevo, pulsa **uploading an existing file** y arrastra los 5 archivos de `docs/web/` (`index.html`, `privacidad.html`, `soporte.html`, `estilo.css` e `icono.svg`). Pulsa **Commit changes**.
3. **Settings** > **Pages** > en **Branch**, elige **main** y la carpeta **/(root)** > **Save**. En uno o dos minutos la política estará en <https://tinychat-up.github.io/educulter-web/privacidad.html> (es la dirección que ya usa la app).

Antes de publicar, **cambia `[CORREO DE CONTACTO]`** por el correo de contacto que quieras dar a los usuarios (aparece en `privacidad.html` y `soporte.html`), o mándaselo a la dirección y Claude Code lo pone.

## 9. Correo de contacto

- [ ] **[CORREO DE CONTACTO]**: el correo público para la política de privacidad, el soporte y App Store Connect. Puede ser uno nuevo solo para la app.
