#!/usr/bin/env python3
"""Un api.telegram.org de mentida per a les proves. Ús: telegram_fals.py PORT CERTIFICAT CLAU REGISTRE

Accepta el token «123456:BO-de-prova» i rebutja la resta, amb les mateixes respostes que el de debò.
"""
import http.server
import json
import ssl
import sys
import urllib.parse

BO = "123456:BO-de-prova"


class Bot(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        cos = self.rfile.read(int(self.headers["Content-Length"]))
        bo = urllib.parse.unquote(self.path) == f"/bot{BO}/SendMessage"
        if bo:
            with open(sys.argv[4], "a", encoding="utf-8") as f:
                f.write(json.dumps(json.loads(cos), ensure_ascii=False) + "\n")
        resposta = json.dumps({"ok": True, "result": {}} if bo else {"ok": False, "error_code": 401, "description": "Unauthorized"})
        self.send_response(200 if bo else 401)
        self.send_header("Content-Type", "application/json")
        self.end_headers()
        self.wfile.write(resposta.encode())

    def log_message(self, *_):
        pass


servidor = http.server.HTTPServer(("127.0.0.1", int(sys.argv[1])), Bot)
context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
context.load_cert_chain(sys.argv[2], sys.argv[3])
servidor.socket = context.wrap_socket(servidor.socket, server_side=True)
servidor.serve_forever()
