#!/bin/zsh
# Comprobación del archive de Release antes de enviarlo a Apple (fase 05L §0.1, D-161).
# Uso: scripts/comprobar_archive.sh [ruta.xcarchive]   (por defecto, build/Educulter.xcarchive)
# Sale con código 1 y «NO SE ENVÍA» si encuentra un punto bloqueante; con 0 si se puede enviar.
set -u
ARCHIVE=${1:-build/Educulter.xcarchive}
APP="$ARCHIVE/Products/Applications/Educulter.app"
[[ -d "$APP" ]] || { echo "No encuentro la app en $APP"; exit 2; }
plist() { /usr/libexec/PlistBuddy -c "Print :$1" "$APP/Info.plist" 2>/dev/null }

bloqueos=()
avisos=()
GAD=$(plist GADApplicationIdentifier)
INTER=$(plist EduculterAdMobIntersticial)
BUNDLE=$(plist CFBundleIdentifier)

# D-161: los identificadores de AdMob pendientes bloquean el envío.
[[ "$GAD" == "ca-app-pub-0000000000000000~0000000000" ]] && bloqueos+=("El ID de la app de AdMob es el marcador de ceros (pega el real en Config/Anuncios-Release.xcconfig).")
[[ "$INTER" == "PENDIENTE" || -z "$INTER" ]] && bloqueos+=("El ID del intersticial de AdMob es PENDIENTE (pega el real en Config/Anuncios-Release.xcconfig).")
# Nunca IDs de prueba de Google en producción.
grep -rlq "3940256099942544" "$APP" && bloqueos+=("El .app contiene IDs de prueba de Google (3940256099942544).")
# Nada del contenido pendiente ni del interruptor de Debug.
[[ -n "$(find "$APP" -path '*pendiente*' -print -quit)" ]] && bloqueos+=("El .app lleva contenido de pendiente/.")
LC_ALL=C grep -aqF "ajusteSimularPremium" "$APP/Educulter" && bloqueos+=("El binario lleva el interruptor de Premium simulado (solo Debug).")
[[ -n "$(find "$APP" -name '*.storekit' -print -quit)" ]] && bloqueos+=("El .app lleva un archivo .storekit.")
# Bundle ID definitivo (D-163).
[[ "$BUNDLE" == "com.educulter.app" || "$BUNDLE" == "com.alejandropaya.educulter" ]] || bloqueos+=("Bundle ID inesperado: $BUNDLE.")
[[ -f "$APP/PrivacyInfo.xcprivacy" ]] || bloqueos+=("Falta PrivacyInfo.xcprivacy.")
# Avisos (no bloquean).
grep -q "example.com/educulter/privacidad" <(LC_ALL=C strings -a "$APP/Educulter") && bloqueos+=("La URL de la política de privacidad es la provisional.")
grep -q "tinychat-up.github.io/educulter-web/privacidad.html" <(LC_ALL=C strings -a "$APP/Educulter") || bloqueos+=("Falta la URL de la política de privacidad.")

echo "Archive: $ARCHIVE"
echo "Bundle: $BUNDLE · AdMob app: $GAD · intersticial: $INTER"
for a in "${avisos[@]}"; do echo "AVISO: $a"; done
if (( ${#bloqueos[@]} )); then
  for b in "${bloqueos[@]}"; do echo "BLOQUEANTE: $b"; done
  echo "NO SE ENVÍA A APPLE."
  exit 1
fi
echo "Sin puntos bloqueantes: se puede enviar."
