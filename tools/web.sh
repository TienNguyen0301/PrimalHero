#!/usr/bin/env bash
# Dùng: tools/web.sh build   xuất bản web vào game/build/web
#       tools/web.sh serve   chạy https://<máy>:8791/ (đổi bằng PORT=...), không tự tắt chương trình khác
set -euo pipefail
cd "$(dirname "$0")/../game"
# rỗng = cây sạch: không file nào đã theo dõi bị sửa, không mã/dữ liệu nào chưa git add mà vẫn vào gói (tests không vào gói; model, ảnh vốn không nằm trong git)
chua_commit() { git status --porcelain -uno -- . ../tools; git -c core.quotePath=false ls-files --others --exclude-standard -- . | grep -iE '\.(gd|tscn|scn|tres|res|json|gdshader|gdextension|cfg|js|html)"?$' | grep -v '^"\?tests/' || true; }
G="${GODOT:-$HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64}"; PORT="${PORT:-8791}"; W=build/web; T=build/tls
case "${1:-}" in
  build)
    mkdir -p $W; touch build/.gdignore
    "$G" --headless --path . --export-release Web $W/primalhero.html
    cp $W/primalhero.html $W/index.html
    [ -f web/shader_san.js ] && cp web/shader_san.js $W/primalhero.nong.js
    python3 ../tools/chia_goi.py $W
    # giấy khai sinh của gói, nằm ngoài thư mục web: tools/kiem_goi.py đối chiếu để không nhận nhầm gói cũ hay gói dựng từ mã chưa commit
    { git rev-parse HEAD 2>/dev/null || echo khong_git; [ -z "$(chua_commit 2>/dev/null)" ] && echo sach || echo ban; (cd $W; sha256sum *.pck); } > build/web.nguon;;
  serve)
    if ss -ltn "sport = :$PORT" | grep -q LISTEN; then echo "Cổng $PORT đang có chương trình khác dùng"; exit 1; fi
    if [ ! -f $T/cert.pem ]; then
      mkdir -p $T; ip=$(hostname -I | cut -d' ' -f1)
      openssl req -x509 -newkey rsa:2048 -nodes -days 365 -keyout $T/key.pem -out $T/cert.pem -subj "/CN=$ip" -addext "subjectAltName=IP:$ip,IP:127.0.0.1,DNS:localhost" 2>/dev/null
    fi
    setsid nohup python3 ../tools/web_serve.py "$PORT" $W $T/cert.pem $T/key.pem > build/web-server.log 2>&1 < /dev/null &
    sleep 1; ss -ltnp "sport = :$PORT";;
  *) sed -n 2,3p "$0"; exit 1;;
esac
