#!/bin/bash
# Regenera scenes/main.tscn a partir da cidade base + scripts de construção (idempotente).
# Uso: GODOT=/caminho/godot tools/pipeline.sh [pasta_do_projeto]
# Atenção: apaga alterações feitas à mão em main.tscn que não estejam nestes scripts.
set -e
G=${GODOT:-godot}
P=${1:-$(cd "$(dirname "$0")/.." && pwd)}
T="$(cd "$(dirname "$0")" && pwd)"
cp "$T/main_base_city.tscn.txt" "$P/scenes/main.tscn"
for s in city office world_extra office_people shops act2_gate; do
  "$G" --headless --path "$P" --script "$T/$s.gd" 2>&1 | grep -E "^(main|office|extra|people|shops|act2)|SCRIPT ERROR|Parse Error|ERROR: .*res://" | head -20
done
