"""Server cho bản công khai đi qua Cloudflare Tunnel: chỉ nghe 127.0.0.1, chỉ gửi file game, không liệt kê thư mục.
Dùng: python3 tools/public_serve.py <port> <build/web-public>"""
import http.server, os, shutil, sys

port, root = int(sys.argv[1]), os.path.abspath(sys.argv[2])
TYPES = {".html": "text/html; charset=utf-8", ".js": "text/javascript", ".wasm": "application/wasm", ".png": "image/png", ".bin": "application/octet-stream"}

class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    timeout = 60

    def do_HEAD(self): self.reply(False)
    def do_GET(self): self.reply(True)

    def reply(self, body):
        name = self.path.split("?")[0].lstrip("/") or "index.html"
        kind = TYPES.get(os.path.splitext(name)[1])
        path = os.path.join(root, name)
        if not kind or "/" in name or name.startswith(".") or not os.path.isfile(path):
            self.send_response(404); self.send_header("Cache-Control", "no-store"); self.send_header("Content-Length", "0"); self.end_headers()
            return
        gz = "gzip" in self.headers.get("Accept-Encoding", "") and os.path.isfile(path + ".gz")
        with open(path + ".gz" if gz else path, "rb") as f:
            self.send_response(200)
            self.send_header("Content-Type", kind)
            self.send_header("Content-Length", str(os.fstat(f.fileno()).st_size))
            self.send_header("Cache-Control", "public, max-age=31536000, immutable, no-transform" if name.startswith("primalhero-") else "no-cache, no-transform")
            self.send_header("X-Content-Type-Options", "nosniff")
            self.send_header("Vary", "Accept-Encoding")
            if gz:
                self.send_header("Content-Encoding", "gzip")
            self.end_headers()
            if body:
                shutil.copyfileobj(f, self.wfile, 1 << 18)

    def log_message(self, fmt, *a): print(self.log_date_time_string(), fmt % a, flush=True)

class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def handle_error(self, request, addr): pass  # người chơi đóng trang giữa chừng

Server(("127.0.0.1", port), Handler).serve_forever()
