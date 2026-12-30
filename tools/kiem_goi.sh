#!/usr/bin/env bash
# Kiểm nội dung gói xuất. Dùng: tools/kiem_goi.sh <thư mục web | .pck> [--nguon <cây>] [--thu] [--liet-ke] [--may-sach]
exec python3 -B "$(cd "$(dirname "$0")" && pwd)/kiem_goi.py" "$@"
