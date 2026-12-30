"""Phục vụ bản thử CHỈ trên máy này (127.0.0.1, http: localhost vẫn là ngữ cảnh an toàn cho Godot web).
Dùng: python3 phuc_vu.py <cổng> <thư mục>"""
import functools, http.server, sys

class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()

http.server.ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), functools.partial(Handler, directory=sys.argv[2])).serve_forever()
