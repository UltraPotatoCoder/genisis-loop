#!/bin/bash
set -e
G=/tmp/godot/Godot_v4.8-stable_linux.x86_64
cp /tmp/main_base_city.tscn /tmp/gl/scenes/main.tscn
for s in city office world_extra; do
  [ -f /tmp/build/$s.gd ] || continue
  $G --headless --path /tmp/gl --script /tmp/build/$s.gd 2>&1 | grep -E "^(main|office|extra)|SCRIPT ERROR|Parse Error|ERROR: .*res://" | head -20
done
