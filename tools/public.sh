#!/usr/bin/env bash
# Bản chơi công khai https://primalhero.tieny.xyz (Cloudflare Tunnel "primal-hero" -> 127.0.0.1:8794)
# Dùng: tools/public.sh update   xuất web và đưa bản mới ra ngoài (server đang chạy tự nhận)
#       tools/public.sh start    bật server và tunnel (cái nào đang chạy thì bỏ qua)
#       tools/public.sh stop     ngừng công khai, chỉ tắt server và tunnel của game này
set -euo pipefail
cd "$(dirname "$0")/../game"
Y="$HOME/.cloudflared/primal-hero.yml"; SRV="tools/public_serve.py 8794"; TUN="cloudflared tunnel --no-autoupdate --config $Y run"
case "${1:-}" in
  update) ../tools/web.sh build; python3 ../tools/public_pack.py build/web build/web-public;;
  start)
    pgrep -f "$SRV" >/dev/null || setsid nohup python3 ../tools/public_serve.py 8794 build/web-public > build/public-server.log 2>&1 < /dev/null &
    pgrep -f "$TUN" >/dev/null || setsid nohup $TUN > build/cloudflared.log 2>&1 < /dev/null &
    sleep 4; pgrep -af "$SRV|$TUN";;
  stop) pkill -f "$TUN" || true; pkill -f "$SRV" || true;;
  *) sed -n 2,5p "$0"; exit 1;;
esac
