#!/usr/bin/env bash
# QA: kiem_goi phải từ chối gói web thiếu một file .pck đã ghi trong giấy khai sinh. Đang ĐỎ từ 30/12/2026.
#   tools/thu_kiem_goi.sh <cây có game/build/web vừa dựng và đang qua kiem_goi>   (chỉ làm trên bản chép tạm, không đụng gói gốc)
set -euo pipefail
S="$(realpath -e "${1:?thiếu cây đã dựng}")"; HERE="$(cd "$(dirname "$0")" && pwd)"; D="$(mktemp -d)"; trap 'rm -rf "$D"' EXIT
cp -r "$S/game/build/web" "$S/game/build/web.nguon" "$D/"
bash "$HERE/kiem_goi.sh" "$D/web" --nguon "$S" >/dev/null || { echo "THU_KIEM_GOI: gói gốc chưa qua kiem_goi, không thử được"; exit 2; }
mv "$D/web/primalhero.them.pck" "$D/cat_ra.pck"
if bash "$HERE/kiem_goi.sh" "$D/web" --nguon "$S" >/dev/null; then echo "  HONG thiếu primalhero.them.pck mà kiem_goi vẫn xanh"; echo "THU_KIEM_GOI: 1 test, 1 hỏng"; exit 1; fi
echo "  DAT  thiếu gói thứ hai thì bị từ chối"; echo "THU_KIEM_GOI: 1 test, 0 hỏng"
