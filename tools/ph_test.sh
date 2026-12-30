#!/usr/bin/env bash
# Kiem tra game Primal Hero. tools/ph_test.sh check | rules | b1|b2|b4|b41|b42 | b32 [d2|d3|d1|d8] | b43_save | b43_map | world | play [seed] | shots <part> <thu_muc> | rua | ruaplay [seed] [thuong|tham|nhat|lo] [safe|danger] | ruashots <part> <thu_muc>
cd "$(dirname "$0")/../game" || exit 1
export XDG_DATA_HOME="${XDG_DATA_HOME:-$PWD/.godot/test_data}"; mkdir -p "$XDG_DATA_HOME"  # bản lưu của test nằm riêng trong từng cây mã nguồn: không đụng bản lưu thật, hai cây chạy song song không dẫm nhau
G="${GODOT:-$HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64}"
run() { # chay va dung ngay khi co loi script
  "$@" 2>&1 | awk '/SCRIPT ERROR|Parse Error/{e=1; print; next} {print; fflush()} e&&/Failed to load|at:/{exit 3}'; return "${PIPESTATUS[0]}"; }
case "$1" in
  check) timeout 60 "$G" --headless --path . --import 2>&1 | grep -E "SCRIPT|Parse|ERROR|res://.*gd:" | sort -u | head -20; for f in $(find scripts tests -name '*.gd'); do echo "$f"; done | wc -l;;
  rules) run timeout 60 "$G" --headless --path . res://tests/test_rules.tscn;;
  b1) run timeout "${T:-90}" "$G" --headless --fixed-fps 60 --path . res://tests/test_b1.tscn;;
  b2) run timeout "${T:-90}" "$G" --headless --fixed-fps 60 --path . res://tests/test_b2.tscn;;
  b4) run timeout "${T:-90}" "$G" --headless --fixed-fps 60 --path . res://tests/test_b4.tscn;;
  b41) run timeout "${T:-300}" "$G" --headless --fixed-fps 60 --path . res://tests/test_b41.tscn;;
  b42) run timeout "${T:-300}" "$G" --headless --fixed-fps 60 --path . res://tests/test_b42.tscn;;
  b32) run timeout "${T:-300}" "$G" --headless --fixed-fps 60 --path . res://tests/test_b32.tscn -- "phan=${2:-}";;
  b43_*) run timeout "${T:-300}" "$G" --headless --fixed-fps 60 --path . "res://tests/test_$1.tscn" -- "${2:-}";;
  b44_*|b45_*) run timeout "${T:-600}" "$G" --headless --fixed-fps 60 --path . "res://tests/test_$1.tscn" -- "${@:2}";;  # b44_ui <cỡ> <man|tran|boot>: đủ mọi tham số
  world) run timeout 60 "$G" --headless --fixed-fps 60 --path . res://tests/test_world.tscn;;
  play) run timeout "${T:-55}" "$G" --headless --fixed-fps 60 --path . res://tests/bot.tscn -- mode=play seed="${2:-7}" hero="${3:-roc}";;
  rua) run timeout "${T:-60}" "$G" --headless --fixed-fps 60 --path . res://tests/test_rua.tscn -- "${2:-}";;
  ruaplay) run timeout "${T:-100}" "$G" --headless --fixed-fps 60 --path . res://tests/bot_rua.tscn -- mode=play seed="${2:-7}" who="${3:-thuong}" route="${4:-safe}" $EXTRA;;
  ruashots) run timeout "${T:-80}" xvfb-run -a -s "-screen 0 1280x1400x24" "$G" --path . --resolution "${RES:-540x960}" --audio-driver Dummy res://tests/bot_rua.tscn -- mode=shots part="$2" out="$3";;
  shots) run timeout "${T:-80}" xvfb-run -a -s "-screen 0 1280x1400x24" "$G" --path . --resolution "${RES:-540x960}" --audio-driver Dummy res://tests/bot.tscn -- mode=shots part="$2" out="$3";;
  *) echo "ph_test: không có phần ${1:-(trống)}" >&2; exit 2;;
esac
