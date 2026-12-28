"""Phục vụ bản web qua HTTPS (Godot cần ngữ cảnh an toàn khi mở từ điện thoại trong mạng LAN).
Dùng: python3 tools/web_serve.py <port> <thư mục> <cert.pem> <key.pem>"""
import functools, http.server, ssl, sys

port, root, cert, key = int(sys.argv[1]), sys.argv[2], sys.argv[3], sys.argv[4]
ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(cert, key)

class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")  # xuất lại là thấy bản mới, không kẹt bản cũ
        super().end_headers()

class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def finish_request(self, request, client_address):  # bắt tay TLS trong luồng riêng
        request.settimeout(30)
        try:
            tls = ctx.wrap_socket(request, server_side=True)
        except (ssl.SSLError, OSError):
            return
        self.RequestHandlerClass(tls, client_address, self)

Server(("0.0.0.0", port), functools.partial(Handler, directory=root)).serve_forever()
