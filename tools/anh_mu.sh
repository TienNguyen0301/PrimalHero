#!/usr/bin/env bash
# anh_mu.sh [thư mục ra]: chụp "ảnh mù" ba ngày đầu (khongchu=1) và ghép mỗi ngày một tấm mu_ngayN.jpg. Cần xvfb và ghep_anh.py.
set -e
cd "$(dirname "$0")/../game"
ra="${1:-$PWD/.godot/anh_mu}"; mkdir -p "$ra"; rm -f "$ra"/n[123]_*.png "$ra"/mu_ngay[123].jpg
export XDG_DATA_HOME="${XDG_DATA_HOME:-$PWD/.godot/test_data}"; mkdir -p "$XDG_DATA_HOME"
G="${GODOT:-$HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64}"
GHEP="${GHEP:-$HOME/lam_viec/ph_b4x/ghep_anh.py}"
timeout "${T:-590}" xvfb-run -a -s "-screen 0 1280x1400x24" "$G" --path . --fixed-fps 60 --resolution "${RES:-540x960}" --audio-driver Dummy res://tests/anh_mu.tscn -- "out=$ra" khongchu=1 2>&1 | grep -E "ANH_MU|SCRIPT|KET THUC|at: .*anh_mu" || true
for d in 1 2 3; do
  l=("$ra"/n${d}_*.png); [ -e "${l[0]}" ] || { echo "anh_mu: ngày $d không có ảnh"; continue; }
  python3 "$GHEP" "$ra/mu_ngay$d.jpg" 4 360 "${l[@]}"; echo "$ra/mu_ngay$d.jpg"
done
