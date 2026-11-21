#!/usr/bin/env bash
set -euo pipefail

FLUTTER_VERSION="3.47.5"

if command -v flutter >/dev/null 2>&1; then
  FLUTTER_BIN="$(command -v flutter)"
else
  FLUTTER_SDK_DIR="${TMPDIR:-/tmp}/athar-portfolio-flutter-${FLUTTER_VERSION}"
  if [[ ! -x "${FLUTTER_SDK_DIR}/bin/flutter" ]]; then
    git clone --depth 1 --branch "${FLUTTER_VERSION}" \
      https://github.com/flutter/flutter.git "${FLUTTER_SDK_DIR}"
  fi
  FLUTTER_BIN="${FLUTTER_SDK_DIR}/bin/flutter"
fi

"${FLUTTER_BIN}" config --no-analytics
"${FLUTTER_BIN}" pub get
"${FLUTTER_BIN}" build web --release --pwa-strategy=none
