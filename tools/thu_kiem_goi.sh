#!/usr/bin/env bash
# QA: kiem_goi phải từ chối gói web thiếu một file .pck đã ghi trong giấy khai sinh.
#   tools/thu_kiem_goi.sh <cây có game/build/web vừa dựng và đang qua kiem_goi> [cây git nguồn]   (chỉ làm trên bản chép tạm, không đụng gói gốc)
set -euo pipefail
S="$(realpath -e "${1:?thiếu cây đã dựng}")"; HERE="$(cd "$(dirname "$0")" && pwd)"; D="$(mktemp -d)"; trap 'rm -rf "$D"' EXIT
N="$(realpath -e "${2:-$S}")"  # cây git để đối chiếu, khi cây đã dựng là bản chép không có git
cp -r "$S/game/build/web" "$S/game/build/web.nguon" "$D/"
bash "$HERE/kiem_goi.sh" "$D/web" --nguon "$N" >/dev/null || { echo "THU_KIEM_GOI: gói gốc chưa qua kiem_goi, không thử được"; exit 2; }
H=0
if bash "$HERE/kiem_goi.sh" "$D/web/primalhero.pck" --nguon "$N" >/dev/null; then echo "  DAT  kiểm riêng primalhero.pck thì qua"; else H=$((H+1)); echo "  HONG kiểm riêng primalhero.pck bị đỏ"; fi
mv "$D/web/primalhero.them.pck" "$D/cat_ra.pck"
if bash "$HERE/kiem_goi.sh" "$D/web" --nguon "$N" >/dev/null; then H=$((H+1)); echo "  HONG thiếu primalhero.them.pck mà kiem_goi vẫn xanh"; else echo "  DAT  thiếu gói thứ hai thì bị từ chối"; fi
echo "THU_KIEM_GOI: 2 test, $H hỏng"; [ $H = 0 ]
