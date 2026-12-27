from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import os

class Page(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path not in ("/", "/health"):
            self.send_error(404)
            return
        body = b"ok\n" if self.path == "/health" else b"Linux Lab 6 | Puras | v1\n"
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

if __name__ == "__main__":
    with ThreadingHTTPServer((os.getenv("BIND", "0.0.0.0"), 8080), Page) as server:
        server.serve_forever()
