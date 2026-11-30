"""API de demostración de contenedores.

Solo usa la librería estándar de Python (no hay nada que instalar).
Toda la configuración llega por variables de entorno.
"""
import json
import os
import socket
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.environ.get("PORT", "8000"))
APP_ENV = os.environ.get("APP_ENV", "local")
APP_VERSION = os.environ.get("APP_VERSION", "0.0.0")
GREETING = os.environ.get("GREETING", "Hola desde el backend de demostración")
API_KEY = os.environ.get("API_KEY", "")


class Handler(BaseHTTPRequestHandler):
    def _send(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/api/health":
            self._send(200, {"status": "ok"})
        elif self.path == "/api/info":
            # Nunca se devuelve el valor de API_KEY, solo si está configurada.
            self._send(200, {
                "servicio": "demo-api",
                "entorno": APP_ENV,
                "version": APP_VERSION,
                "saludo": GREETING,
                "contenedor": socket.gethostname(),
                "api_key_configurada": bool(API_KEY),
            })
        else:
            self._send(404, {"error": "no encontrado"})

    def log_message(self, fmt, *args):
        print("%s - %s" % (self.address_string(), fmt % args), flush=True)


if __name__ == "__main__":
    print(f"demo-api escuchando en el puerto {PORT} (entorno: {APP_ENV})", flush=True)
    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
