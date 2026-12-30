#!/usr/bin/env bash
# Nạp bản lưu khởi đầu vào thư mục lưu RIÊNG của bản thử (máy bàn). Bản web thì dùng ?nap=<tên>.
#   tools/nap_ban_luu_thu.sh <tên trong tools/ban_thu/luu | moi | file.json> [thư mục lưu, mặc định $XDG_DATA_HOME/primal-hero-thu]
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
[ $# -ge 1 ] || { sed -n 2,3p "$0"; ls "$HERE/ban_thu/luu"; exit 1; }
D="$(realpath -m "${2:-${XDG_DATA_HOME:-$HOME/.local/share}/primal-hero-thu}")"
[ "$(basename "$D")" = primal-hero-thu ] || { echo "TỪ CHỐI: chỉ ghi vào thư mục tên primal-hero-thu (bản thật là primal-hero), không phải $D" >&2; exit 1; }
if [ "$1" != moi ]; then
  F="$HERE/ban_thu/luu/$1.json"; [ -f "$F" ] || F="$1"
  [ -f "$F" ] && python3 -I -c 'import json,sys; d=json.load(open(sys.argv[1])); assert d["schema_version"]==3' "$F" || { echo "TỪ CHỐI: không phải bản lưu: $1" >&2; exit 1; }
fi
mkdir -p "$D"; T="$(date +%Y%m%d-%H%M%S)"
for p in "$D"/save_rua.json "$D"/save_rua.json.bak "$D"/save_rua.json.tmp; do [ ! -f "$p" ] || mv "$p" "$p.truoc-nap-$T"; done
[ "$1" = moi ] || cp "$F" "$D/save_rua.json"
echo "Đã nạp '$1' vào $D (bản cũ, nếu có, đổi tên đuôi .truoc-nap-$T). Tắt game trước khi nạp."
