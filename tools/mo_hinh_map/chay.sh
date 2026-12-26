#!/bin/sh
# So mô hình với luật thật: cùng map, cùng đường đi, từng mùa phải giống nhau.
# GODOT_BIN=<file godot> GAME=<thư mục game> sh chay.sh [hạt] [lượt mỗi phiếu mẫu] [số map ngẫu nhiên]
set -e
nha=$(cd "$(dirname "$0")" && pwd)
GAME=$(cd "${GAME:-$nha/../../game}" && pwd); export GAME
cho=$(mktemp -d); mkdir "$cho/g"
cp -r "$GAME/systems" "$GAME/state" "$GAME/data" "$nha/so.gd" "$cho/g/"
cp "$nha"/*.js "$nha"/*.json "$cho/"
printf 'config_version=5\n[application]\nconfig/name="so"\nconfig/features=PackedStringArray("4.8")\n' > "$cho/g/project.godot"
cd "$cho"
node so.js tao "${1:-1}" "${2:-20}" "${3:-60}"
XDG_DATA_HOME="$cho" timeout 60 "$GODOT_BIN" --headless --path g --import > nhap.log 2>&1 || true
XDG_DATA_HOME="$cho" timeout 90 "$GODOT_BIN" --headless --path g -s res://so.gd -- "$cho/jobs.json" "$cho/ra.txt" > godot.log 2>&1 || true
grep -m3 -A3 "SCRIPT ERROR" godot.log || true
node so.js xem "${1:-1}" "${2:-20}" "${3:-60}"
