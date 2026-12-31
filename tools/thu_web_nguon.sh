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
rm "$D/r/game/scripts/mới.gd"
for ten in 'nhay"kep.gd' 'gach\cheo.gd' canh.scn tai.res x.gdextension HOA.GD; do echo x > "$D/r/game/scripts/$ten"; ktra ban "file chưa git add: $ten"; rm "$D/r/game/scripts/$ten"; done
ktra sach "xoá hết file lạ thì sạch lại"
# tools/ph_test.sh: tên lạ phải thoát khác 0, tên regq.sh đang dùng vẫn chạy (Godot giả thoát 0, không chạy test thật)
printf '#!/bin/sh\nexit 0\n' > "$D/godot_ok"; chmod +x "$D/godot_ok"
pt() { local r=0; GODOT="$D/godot_ok" XDG_DATA_HOME="$D/xdg" bash "$HERE/ph_test.sh" "$@" >/dev/null 2>&1 || r=$?; echo $r; }
sai() { N=$((N+1)); if [ "$(pt "$@")" != 0 ]; then echo "  DAT  từ chối: $*"; else H=$((H+1)); echo "  HONG nhận tên lạ mà thoát 0: $*"; fi; }
dung() { N=$((N+1)); if [ "$(pt "$@")" = 0 ]; then :; else H=$((H+1)); echo "  HONG từ chối lệnh hợp lệ: $*"; fi; }
for t in khong_co "b32 zzz" "rua zzz" "b41 zzz" "rules zzz" "b43_map zzz" "b43_dau zzz" "b43_qa5 zzz" "b43_vi zzz" "b43_exploit zzz" "b43_thoai zzz" "b43_cuoi 9" "b43_dinh zzz" "b44_ui 1x1" "b44_ui 360x640 zzz" "b45_goi_y zzz" "b45_xuyen 9"; do sai $t; done
for p in turtle mammoth pangolin triceratops dragon deer; do dung b43_map $p; dung b43_dau $p; done
for p in d2_dem d2_khac d3 d1_buff d1_nguon d8 d2; do dung b32 $p; done
for p in $(seq 1 26) thu_ma thu_te thu_ro thu_ba thu_hu cuoi cuoi2; do dung rua $p; done
for p in luu thuong cong; do dung b43_qa5 $p; done; for p in vi nha khac quet; do dung b43_vi $p; done; for p in 1 2 3 4 5 lung; do dung b45_xuyen $p; done
for t in rules world b1 b2 b4 b41 b42 b32 rua b43_save b43_dinh b43_thoai b43_gateb b44_loi b44_qa_d b44_tmp b45_goi_y b45_xuyen "b44_ui 360x640 man" "b44_ui 768x1024 tran" "b44_ui 360x640 boot"; do dung $t; done
for f in "$HERE"/../game/tests/test_b4[345]_*.tscn; do t="$(basename "$f" .tscn)"; dung "${t#test_}"; done
echo "THU_WEB_NGUON: $N test, $H hỏng"; [ $H = 0 ]
