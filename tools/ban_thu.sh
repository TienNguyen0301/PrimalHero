#!/usr/bin/env bash
# Bản thử nội bộ: bật bốn công tắc CHỈ ở bản chép, thư mục lưu riêng primal-hero-thu, không đổi một byte của cây nguồn.
#   tools/ban_thu.sh <cây nguồn> <cây đích>   chép và sửa bản chép (gọi lại để cập nhật)
#   tools/ban_thu.sh web  <đích>              xuất web release vào <đích>/game/build/web
#   tools/ban_thu.sh chay <đích> [cổng=8796]  phục vụ http://127.0.0.1:<cổng>/ (chỉ máy này)
#   tools/ban_thu.sh dung <đích>              tắt máy chủ do lệnh chay bật
#   tools/ban_thu.sh may  <đích> [nap=c34 | fps=all giay=30 ...]   chạy trên máy bàn
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; G="${GODOT:-$HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64}"
loi() { echo "TỪ CHỐI: $*" >&2; exit 1; }
dich() { D="$(realpath -e "$1" 2>/dev/null)" || loi "không có thư mục $1"; [ -f "$D/.ban_thu" ] || loi "$D không phải bản thử do script này dựng"; }
bam() { (cd "$1/game" && find . \( -path ./.godot -o -path ./build \) -prune -o -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -c1-64); }

case "${1:-}" in
  # bản chép không có git nên giấy khai sinh dùng mã commit của cây nguồn
  web) dich "$2"; bash "$D/tools/web.sh" build; { cat "$D/.nguon"; tail -n +3 "$D/game/build/web.nguon"; } > "$D/game/build/web.tam"; mv "$D/game/build/web.tam" "$D/game/build/web.nguon"; echo "Xong: $D/game/build/web"; bash "$HERE/kiem_goi.sh" "$D/game/build/web" --thu --nguon "$(cat "$D/.ban_thu")";;
  chay) dich "$2"; P="${3:-8796}"; W="$D/game/build/web"
    case "$P" in 8791|8792|8793|8794|8795) loi "cổng $P dành cho bản thật/bản công khai đang chạy trên máy (và chung origin thì chung bộ nhớ trình duyệt)";; esac
    [ -f "$W/index.html" ] || loi "chưa xuất: chạy '$0 web $D' trước"
    [ -z "$(ss -Hltn "sport = :$P")" ] || loi "cổng $P đang có chương trình khác dùng"
    setsid nohup python3 -I "$HERE/ban_thu/phuc_vu.py" "$P" "$W" > "$D/may_chu.log" 2>&1 < /dev/null &
    echo "$! $P" > "$D/.may_chu"; sleep 1; [ -n "$(ss -Hltn "sport = :$P")" ] || loi "máy chủ không lên, xem $D/may_chu.log"
    echo "http://127.0.0.1:$P/   (nạp bản lưu: ?nap=c34 ; đo FPS: ?fps=all&giay=30 ; tắt: $0 dung $D)";;
  dung) dich "$2"; [ -f "$D/.may_chu" ] || { echo "không có máy chủ nào"; exit 0; }
    read -r PID P < "$D/.may_chu"
    if tr '\0' ' ' < "/proc/$PID/cmdline" 2>/dev/null | grep -qF "phuc_vu.py $P $D/"; then kill "$PID"; echo "đã tắt cổng $P"; else echo "tiến trình $PID không còn là máy chủ của bản thử, không đụng"; fi
    rm -f "$D/.may_chu";;
  may) dich "$2"; shift 2; exec "$G" --path "$D/game" --resolution 540x960 -- "$@";;
  ""|-h|--help) sed -n 2,7p "$0"; exit 1;;
  *) [ $# -eq 2 ] || { sed -n 2,7p "$0"; exit 1; }
    S="$(realpath -e "$1")"; D="$(realpath -m "$2")"
    [ -f "$S/game/project.godot" ] || loi "$S không có game/project.godot"
    case "$D/" in "$S"/*) loi "đích nằm trong cây nguồn";; /mnt/hdd/*) loi "đích nằm trên ổ chứa repo (/mnt/hdd)";; esac
    case "$S/" in "$D"/*) loi "cây nguồn nằm trong đích";; esac
    P="$D"; while [ ! -d "$P" ]; do P="$(dirname "$P")"; done
    git -C "$P" rev-parse --is-inside-work-tree >/dev/null 2>&1 && loi "đích nằm trong một repo git"
    [ -e "$D" ] && [ ! -f "$D/.ban_thu" ] && [ -n "$(ls -A "$D")" ] && loi "$D đã có nội dung khác, chọn thư mục mới"
    H1="$(bam "$S")"
    mkdir -p "$D/game" "$D/tools"; echo "$S" > "$D/.ban_thu"
    rm -rf "$D/game/build/web" "$D/game/build/web.nguon"  # bản web cũ: chép mã mới thì phải xuất lại, không phục vụ nhầm
    rsync -a --delete --exclude /build/ "$S/game/" "$D/game/"
    { git -C "$S" rev-parse HEAD 2>/dev/null || echo khong_git; [ -z "$(git -C "$S" status --porcelain -uno -- game tools 2>/dev/null; git -c core.quotePath=false -C "$S" ls-files --others --exclude-standard -- game 2>/dev/null | grep -iE '\.(gd|tscn|scn|tres|res|json|gdshader|gdextension|cfg|js|html)"?$' | grep -v '^"\?game/tests/'; git -C "$HERE" status --porcelain -- ban_thu 2>/dev/null)" ] && echo sach || echo ban; } > "$D/.nguon"
    cp "$S/tools/web.sh" "$S/tools/chia_goi.py" "$S/tools/goi_dau.txt" "$D/tools/"
    mkdir -p "$D/game/thu/luu"; cp "$HERE/ban_thu/"{khoi.gd,khoi.tscn,dau.gd} "$D/game/thu/"
    cp "$HERE/ban_thu/luu/"*.json "$D/game/thu/luu/"
    cp "$S/game/tests/perf_b44.gd" "$D/game/thu/do_fps.gd"; cp "$S/game/tests/luu_fps/"b44_ngay*.json "$D/game/thu/luu/"
    python3 -I - "$D/game" <<'PY'
import re, sys
g = sys.argv[1]
def sua(f, cu, moi):
    p = g + "/" + f; t = open(p, encoding="utf-8").read(); t, n = re.subn(cu, lambda m: moi, t, flags=re.M)
    assert n == 1, "%s: cần đúng một chỗ khớp %s, thấy %d" % (f, cu, n); open(p, "w", encoding="utf-8").write(t)
sua("data/poi.json", r'"on": \{[^}]*\}', '"on": {"trail": true, "vein": true, "alpha": true, "chest": true}')
sua("project.godot", r'^config/name=.*$', 'config/name="Beastback BẢN THỬ NỘI BỘ"')
sua("project.godot", r'^config/use_custom_user_dir=.*$', 'config/use_custom_user_dir=true')
sua("project.godot", r'^config/custom_user_dir_name=.*$', 'config/custom_user_dir_name="primal-hero-thu"')
sua("project.godot", r'^run/main_scene=.*$', 'run/main_scene="res://thu/khoi.tscn"')
sua("project.godot", r'^\[autoload\]$', '[autoload]\nBanThu="*res://thu/dau.gd"')
PY
    [ "$(bam "$S")" = "$H1" ] || loi "CÂY NGUỒN ĐÃ ĐỔI trong lúc dựng (hoặc có tiến trình khác đang ghi vào đó): dựng lại"
    [ -d "$D/game/.godot/imported" ] || "$G" --headless --path "$D/game" --import
    echo "Bản thử ở $D (nguồn $S, mã băm trước = sau: ${H1:0:16})";;
esac
