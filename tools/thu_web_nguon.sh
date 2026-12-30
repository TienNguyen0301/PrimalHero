#!/usr/bin/env bash
# QA: giấy khai sinh gói web (tools/web.sh build) phải ghi "ban" khi trong game/ có file chưa commit, kể cả file git chưa theo dõi
# (Godot vẫn đóng nó vào gói). Chạy trong repo giả với Godot giả, không xuất thật.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; D="$(mktemp -d)"; trap 'rm -rf "$D"' EXIT; N=0; H=0
mkdir -p "$D/r/game/scripts" "$D/r/tools"; cp "$HERE/web.sh" "$D/r/tools/"; : > "$D/r/tools/chia_goi.py"
printf '#!/bin/sh\nfor f in "$@"; do case "$f" in *.html) echo html > "$f"; echo pck > "${f%%.html}.pck";; esac; done\n' > "$D/godot_gia"; chmod +x "$D/godot_gia"
printf 'build/\n' > "$D/r/game/.gitignore"; echo 'extends Node' > "$D/r/game/scripts/a.gd"
git -C "$D/r" init -q; git -C "$D/r" add -A; git -C "$D/r" -c user.name=qa -c user.email=qa@localhost commit -qm goc
ktra() { GODOT="$D/godot_gia" bash "$D/r/tools/web.sh" build >/dev/null; local co; co="$(sed -n 2p "$D/r/game/build/web.nguon")"; N=$((N+1))
  if [ "$co" = "$1" ]; then echo "  DAT  $2"; else H=$((H+1)); echo "  HONG $2: giấy ghi '$co', muốn '$1'"; fi; }
ktra sach "cây sạch"
echo '# sua' >> "$D/r/game/scripts/a.gd"; ktra ban "file đã theo dõi bị sửa"; git -C "$D/r" checkout -q -- game/scripts/a.gd
echo 'extends Node' > "$D/r/game/scripts/moi.gd"; ktra ban "script mới chưa git add (vẫn vào gói)"
rm "$D/r/game/scripts/moi.gd"; echo x > "$D/r/game/scripts/mới.gd"; ktra ban "script mới tên có dấu"
echo "THU_WEB_NGUON: $N test, $H hỏng"; [ $H = 0 ]
