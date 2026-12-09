"""Servidor local para testar a versão Web: python deploy/servidor_local.py [porta]

Serve build/web com o tipo MIME correto para .wasm (necessário para o Godot).
"""
import functools
import http.server
import pathlib
import sys

PASTA = pathlib.Path(__file__).resolve().parent.parent / "build" / "web"
PORTA = int(sys.argv[1]) if len(sys.argv) > 1 else 8060


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".wasm": "application/wasm",
        ".js": "application/javascript",
        ".pck": "application/octet-stream",
    }

    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        super().end_headers()


if __name__ == "__main__":
    handler = functools.partial(Handler, directory=str(PASTA))
    print(f"Detetive LGPD em http://localhost:{PORTA}")
    http.server.ThreadingHTTPServer(("", PORTA), handler).serve_forever()
