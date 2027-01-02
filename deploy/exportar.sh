#!/usr/bin/env bash
# Exporta a versão Web para build/web. Uso: GODOT=/caminho/godot deploy/exportar.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
mkdir -p build/web
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release "Web" build/web/index.html
# O tocador de música precisa vir antes do motor. O código mora em scripts/Musica.gd.
awk '/^const JS := """/{f=1;next} f&&/^"""/{exit} f' scripts/Musica.gd > build/web/musica.js
test -s build/web/musica.js
ls -la build/web
