#!/usr/bin/env bash
# Gói cho bản gửi leader (ALPHA 1): như bản phát hành, chỉ khác thư mục lưu, để không nạp bản lưu của bản công khai/bản thử.
# Không triển khai, không tạo tên miền: chỉ dựng và phục vụ trên máy này. Xem docs/ALPHA_BAN_GUI_LEADER.md.
#   tools/ban_alpha.sh [--dien-tap] <cây nguồn sạch> <thư mục đích ngoài repo> [thư mục lưu=primal-hero-alpha1]
#                                             chép, đổi thư mục lưu, xuất web release, kiểm gói (cả máy sạch vào ngày 1)
#   tools/ban_alpha.sh chay <đích> [cổng=8789]  phục vụ http://127.0.0.1:<cổng>/ (chỉ máy này)
#   tools/ban_alpha.sh dung <đích>              tắt máy chủ do lệnh chay bật
# Công tắc đúng theo commit nguồn. Chưa bật đủ bốn thì từ chối, trừ --dien-tap (gói chỉ để tập dượt).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; G="${GODOT:-$HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64}"
loi() { echo "TỪ CHỐI: $*" >&2; exit 1; }
dich() { D="$(realpath -e "$1" 2>/dev/null)" || loi "không có thư mục $1"; [ -f "$D/.ban_alpha" ] || loi "$D không phải gói do script này dựng"; }
canh_bao() { printf '\n############################################\n#  DIỄN TẬP, KHÔNG GỬI  (%s)\n############################################\n\n' "$1"; }
bam() { (cd "$1/game" && find . \( -path ./.godot -o -path ./build -o -path ./project.godot \) -prune -o -type f -print0 | LC_ALL=C sort -z | xargs -0 sha256sum | sha256sum | cut -c1-64); }
# cùng cách xét "cây sạch" như tools/web.sh, thêm mọi file git chưa theo dõi mà Godot đóng vào gói được
chua_commit() { git -C "$1" status --porcelain -uno -- game tools; git -c core.quotePath=false -C "$1" ls-files --others --exclude-standard -- game | grep -iE '\.(gd|tscn|scn|tres|res|json|gdshader|gdextension|cfg|js|html)"?$' | grep -v '^"\?game/tests/' || true; }

case "${1:-}" in
  chay) dich "${2:?thiếu thư mục đích}"; P="${3:-8789}"; W="$D/game/build/web"
    [[ "$P" =~ ^[0-9]+$ ]] && P=$((10#$P)) || loi "cổng '$P' không phải số"
    [ "$P" -ge 8791 ] && [ "$P" -le 8798 ] && loi "cổng 8791–8798 dành cho bản công khai và bản thử trên máy (chung origin thì chung bộ nhớ trình duyệt)"
    [ -f "$D/.dat" ] || loi "gói chưa qua kiểm, dựng lại"
    [ -z "$(ss -Hltn "sport = :$P")" ] || loi "cổng $P đang có chương trình khác dùng"
    [ -f "$D/.dien_tap" ] && canh_bao "gói dựng với --dien-tap"
    setsid nohup python3 -I "$HERE/ban_thu/phuc_vu.py" "$P" "$W" > "$D/may_chu.log" 2>&1 < /dev/null &
    echo "$! $P" > "$D/.may_chu"; sleep 1; [ -n "$(ss -Hltn "sport = :$P")" ] || loi "máy chủ không lên, xem $D/may_chu.log"
    echo "http://127.0.0.1:$P/   (tắt: $0 dung $D)";;
  dung) dich "${2:?thiếu thư mục đích}"; [ -f "$D/.may_chu" ] || { echo "không có máy chủ nào"; exit 0; }
    read -r PID P < "$D/.may_chu"
    if tr '\0' ' ' < "/proc/$PID/cmdline" 2>/dev/null | grep -qF "phuc_vu.py $P $D/"; then kill "$PID"; echo "đã tắt cổng $P"; else echo "tiến trình $PID không còn là máy chủ của gói này, không đụng"; fi
    rm -f "$D/.may_chu";;
  ""|-h|--help) sed -n 2,9p "$0"; exit 1;;
  *) DT=0; [ "$1" = --dien-tap ] && { DT=1; shift; }
    [ $# -eq 2 ] || [ $# -eq 3 ] || { sed -n 2,9p "$0"; exit 1; }
    S="$(realpath -e "$1")"; D="$(realpath -m "$2")"; LUU="${3:-primal-hero-alpha1}"
    [[ "$LUU" =~ ^primal-hero-alpha[0-9a-z-]*$ ]] || loi "thư mục lưu '$LUU': phải bắt đầu bằng primal-hero-alpha (chữ thường, số, gạch ngang)"
    [ -f "$S/game/project.godot" ] || loi "$S không có game/project.godot"
    case "$D/" in "$S"/*) loi "đích nằm trong cây nguồn";; /mnt/hdd/*) loi "đích nằm trên ổ chứa repo (/mnt/hdd)";; esac
    case "$S/" in "$D"/*) loi "cây nguồn nằm trong đích";; esac
    P="$D"; while [ ! -d "$P" ]; do P="$(dirname "$P")"; done
    git -C "$P" rev-parse --is-inside-work-tree >/dev/null 2>&1 && loi "đích nằm trong một repo git"
    [ -e "$D" ] && [ ! -f "$D/.ban_alpha" ] && [ -n "$(ls -A "$D")" ] && loi "$D đã có nội dung khác, chọn thư mục mới"
    [ -f "$D/.may_chu" ] && loi "máy chủ của gói còn bật: chạy '$0 dung $D' trước"
    C="$(git -C "$S" rev-parse HEAD)" || loi "$S không phải cây git"
    BAN="$(chua_commit "$S")" || loi "không đọc được trạng thái git của $S"
    [ -z "$BAN" ] || loi "cây nguồn CHƯA SẠCH:"$'\n'"$BAN"
    # công tắc: in đúng như commit, không sửa
    TT="$(python3 -I -c 'import json,sys; on=json.load(sys.stdin)["on"]; assert sorted(on)==["alpha","chest","trail","vein"] and all(type(v) is bool for v in on.values()), on; print(" ".join("%s=%s"%(k,"bật" if on[k] else "TẮT") for k in ["trail","vein","alpha","chest"]))' < <(git -C "$S" show HEAD:game/data/poi.json))" || loi "không đọc được bốn công tắc trong game/data/poi.json"
    echo "nguồn $S @ ${C:0:7}"; echo "công tắc: $TT"; echo "thư mục lưu: $LUU"
    case "$TT" in
      *TẮT*) [ $DT = 1 ] || loi "chưa bật đủ bốn công tắc ($TT). Bản gửi leader cần cả bốn (ALPHA_1_REQUIREMENTS mục 1); tập dượt thì thêm --dien-tap"
             case "$TT" in *bật*) loi "công tắc bật lẻ: kiem_goi chỉ nhận bốn cái cùng tắt hoặc cùng bật";; esac
             CT=tat;;
      *) CT=bat;;
    esac
    [ $DT = 1 ] && canh_bao "công tắc: $TT"
    H1="$(bam "$S")"
    mkdir -p "$D/game" "$D/tools"; echo "$S" > "$D/.ban_alpha"; rm -f "$D/.dat" "$D/.dien_tap"; [ $DT = 1 ] && : > "$D/.dien_tap"
    rm -rf "$D/game/build"  # không phục vụ nhầm gói cũ
    rsync -a --delete --exclude /build/ "$S/game/" "$D/game/"
    cp "$S/tools/web.sh" "$S/tools/chia_goi.py" "$S/tools/goi_dau.txt" "$D/tools/"
    python3 -I - "$D/game/project.godot" "$LUU" <<'PY'
import re, sys
p, ten = sys.argv[1], sys.argv[2]; t = open(p, encoding="utf-8").read()
assert re.search(r'^config/use_custom_user_dir=true$', t, re.M), "project.godot chưa bật use_custom_user_dir"
t, n = re.subn(r'^config/custom_user_dir_name=.*$', 'config/custom_user_dir_name="%s"' % ten, t, flags=re.M)
assert n == 1, "cần đúng một dòng custom_user_dir_name, thấy %d" % n
open(p, "w", encoding="utf-8").write(t)
PY
    [ "$(bam "$D")" = "$H1" ] && [ "$(bam "$S")" = "$H1" ] || loi "bản chép khác cây nguồn ngoài project.godot, hoặc cây nguồn đổi trong lúc dựng"
    [ "$(diff "$S/game/project.godot" "$D/game/project.godot" | grep -c '^>')" = 1 ] || loi "project.godot khác nhiều hơn một dòng"
    [ -d "$D/game/.godot/imported" ] || "$G" --headless --path "$D/game" --import
    bash "$D/tools/web.sh" build
    # bản chép không có git nên giấy khai sinh dùng mã commit của cây nguồn
    { echo "$C"; echo sach; tail -n +3 "$D/game/build/web.nguon"; } > "$D/game/build/web.tam"; mv "$D/game/build/web.tam" "$D/game/build/web.nguon"
    bash "$HERE/kiem_goi.sh" "$D/game/build/web" --nguon "$S" --luu "$LUU" --cong-tac "$CT" --may-sach
    : > "$D/.dat"; echo "Xong: $D/game/build/web (commit ${C:0:7}, công tắc: $TT, thư mục lưu $LUU)"
    [ $DT = 1 ] && canh_bao "gói này chỉ để tập dượt"; true;;
esac
