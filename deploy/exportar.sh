#!/usr/bin/env bash
# Exporta a versão Web para build/web. Uso: GODOT=/caminho/godot deploy/exportar.sh
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
mkdir -p build/web
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release "Web" build/web/index.html
ls -la build/web
