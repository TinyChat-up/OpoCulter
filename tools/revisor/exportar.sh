#!/usr/bin/env bash
# Genera el volcado de ítems del revisor con el motor real de la app (Linux o Mac).
#   tools/revisor/exportar.sh [semillas=200]
# Compila Educulter/Core (solo los archivos que usan Foundation) + tools/revisor/swift/main.swift
# en tools/revisor/.build y escribe:
#   docs/revision/items.jsonl     una pregunta por línea (semillas × 6 niveles de cada plantilla + estáticos)
#   docs/revision/sesiones.jsonl  sesiones diarias simuladas con ConstructorSesion
# Los dos archivos son grandes y no se suben al repositorio (.gitignore); se regeneran con este comando.
set -euo pipefail
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
SEMILLAS="${1:-200}"
BUILD="$RAIZ/tools/revisor/.build"
SWIFTC="${SWIFTC:-$(command -v swiftc || true)}"
if [ -z "$SWIFTC" ] && [ -x /opt/swiftdl/swift-6.0.3-RELEASE-ubuntu24.04/usr/bin/swiftc ]; then
  SWIFTC=/opt/swiftdl/swift-6.0.3-RELEASE-ubuntu24.04/usr/bin/swiftc
fi
[ -n "$SWIFTC" ] || { echo "No hay swiftc (Linux: instala la cadena de Swift 6 de swift.org; ver README)"; exit 2; }

# Archivos del núcleo que no dependen de frameworks de Apple (SwiftUI, SwiftData, StoreKit, UIKit…).
cd "$RAIZ"
ARCHIVOS=$(grep -rL "import \(SwiftUI\|SwiftData\|StoreKit\|UIKit\|GoogleMobileAds\|UserMessagingPlatform\|AppTrackingTransparency\|Network\|CryptoKit\|Observation\)" Educulter/Core --include=*.swift | sort)
mkdir -p "$BUILD"
HUELLA=$( (echo "$ARCHIVOS"; cat $ARCHIVOS tools/revisor/swift/main.swift; "$SWIFTC" --version 2>&1) | (sha256sum 2>/dev/null || shasum -a 256) | cut -c1-16)
if [ ! -x "$BUILD/exportar" ] || [ "$(cat "$BUILD/huella" 2>/dev/null)" != "$HUELLA" ]; then
  echo "Compilando el exportador (tarda unos minutos)…"
  rm -rf "$BUILD/src" && mkdir -p "$BUILD/src"
  for f in $ARCHIVOS; do mkdir -p "$BUILD/src/$(dirname "$f")"; cp "$f" "$BUILD/src/$f"; done
  # Solo en la copia de compilación: el comprobador de tipos de Swift 6.0 en Linux no resuelve a
  # tiempo este diccionario literal; se le da el tipo explícito. No cambia el resultado.
  sed -i.bak 's/"orden": c\.orden\.rawValue\]) { \$1 }/"orden": c.orden.rawValue] as [String: String]) { $1 }/' \
    "$BUILD/src/Educulter/Core/Content/Generadores/GeneradoresGramatica.swift"
  (cd "$BUILD/src" && "$SWIFTC" -O -module-name Educulter $ARCHIVOS "$RAIZ/tools/revisor/swift/main.swift" -o "$BUILD/exportar")
  echo "$HUELLA" > "$BUILD/huella"
fi
mkdir -p docs/revision
"$BUILD/exportar" Educulter/Content docs/revision/items.jsonl "$SEMILLAS" docs/revision/sesiones.jsonl
