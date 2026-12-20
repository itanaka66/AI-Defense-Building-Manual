# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 14 — Chapter 4: The Relay Program
# Section: 4.1 relay.py
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

cat > /opt/ai-defense-relay/relay.py <<'PY'
#!/usr/bin/env python3
import os
import json
import ssl
import hmac
import base64
import urllib.request
import urllib.error
from pathlib import Path
from urllib.parse import urlsplit, parse_qs
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

BIND_HOST = "192.168.0.220"
BIND_PORT = 8765
ALLOWED_CLIENT = "192.168.0.33"
INDEXER_URL = "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search"

ALLOWED_FIELDS = (
    "timestamp",
    "agent.id",
    "agent.ip",
    "agent.name",
    "manager.name",
    "rule.level",
    "rule.description",
    "rule.id",
    "location",
    "decoder.name",
)

def credential(name):
    directory = os.environ.get("CREDENTIALS_DIRECTORY")
    if not directory:
        raise RuntimeError("Systemd credentials unavailable")
    return (Path(directory) / name).read_bytes().strip()

API_TOKEN = credential("relay-token")
INDEXER_PASSWORD = credential("indexer-password").decode("utf-8")

INDEXER_AUTH = "Basic " + base64.b64encode(
    ("ai-defense-reader:" + INDEXER_PASSWORD).encode()
).decode()

INDEXER_TLS = ssl.create_default_context(
    cafile=os.environ["CREDENTIALS_DIRECTORY"] + "/indexer-ca"
)

SERVER_TLS = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
SERVER_TLS.minimum_version = ssl.TLSVersion.TLSv1_2
SERVER_TLS.load_cert_chain(
    os.environ["CREDENTIALS_DIRECTORY"] + "/server-cert",
    os.environ["CREDENTIALS_DIRECTORY"] + "/server-key",
)

def sanitize_alert(source):
    result = {}
    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "rule.level":
            if isinstance(value, int) and not isinstance(value, bool):
                result[field] = value
        elif isinstance(value, str):
            result[field] = value[:512]

    return result

class RelayHandler(BaseHTTPRequestHandler):
    server_version = "AI-Defense-Relay"
    sys_version = ""

    def log_message(self, fmt, *args):
        print("relay client=%s %s" % (self.client_address[0], fmt % args),
              flush=True)

    def send_json(self, status, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.client_address[0] != ALLOWED_CLIENT:
            self.send_json(403, {"error": "forbidden"})
            return

        auth = self.headers.get("Authorization", "")
        expected = "Bearer " + API_TOKEN.decode("utf-8")
        if not hmac.compare_digest(auth, expected):
            self.send_json(401, {"error": "unauthorized"})
            return

        parsed = urlsplit(self.path)

        if parsed.path == "/health":
            self.send_json(200, {"status": "ok"})
            return

        if parsed.path != "/v1/alerts":
            self.send_json(404, {"error": "not_found"})
            return

        params = parse_qs(parsed.query, strict_parsing=True)
        if set(params) - {"limit", "since_minutes"}:
            self.send_json(400, {"error": "unsupported_parameter"})
            return
        if any(len(v) != 1 for v in params.values()):
            self.send_json(400, {"error": "invalid_parameter"})
            return

        try:
            limit = int(params.get("limit", ["50"])[0])
            since = int(params.get("since_minutes", ["15"])[0])
        except ValueError:
            self.send_json(400, {"error": "invalid_parameter"})
            return

        if not 1 <= limit <= 100 or not 1 <= since <= 1440:
            self.send_json(400, {"error": "parameter_out_of_range"})
            return

        query = {
            "size": limit,
            "track_total_hits": False,
            "sort": [{"timestamp": {"order": "desc"}}],
            "_source": list(ALLOWED_FIELDS),
            "query": {
                "range": {
                    "timestamp": {
                        "gte": "now-%dm" % since
                    }
                }
            }
        }

        request = urllib.request.Request(
            INDEXER_URL,
            data=json.dumps(query).encode("utf-8"),
            headers={
                "Authorization": INDEXER_AUTH,
                "Content-Type": "application/json",
                "Accept": "application/json",
            },
            method="POST",
        )

        try:
            with urllib.request.urlopen(
                request, context=INDEXER_TLS, timeout=10
            ) as response:
                raw = response.read(2 * 1024 * 1024 + 1)

            if len(raw) > 2 * 1024 * 1024:
                self.send_json(502, {"error": "upstream_response_too_large"})
                return

            data = json.loads(raw)
            hits = data.get("hits", {}).get("hits", [])
            alerts = [
                sanitize_alert(hit.get("_source", {}))
                for hit in hits
                if isinstance(hit.get("_source"), dict)
            ]
            self.send_json(200, {
                "count": len(alerts),
                "alerts": alerts
            })

        except Exception:
            self.send_json(502, {"error": "indexer_unavailable"})

    def do_POST(self):
        self.send_json(405, {"error": "method_not_allowed"})

    def do_PUT(self):
        self.send_json(405, {"error": "method_not_allowed"})

    def do_DELETE(self):
        self.send_json(405, {"error": "method_not_allowed"})

    def do_HEAD(self):
        self.send_json(405, {"error": "method_not_allowed"})

class RelayServer(ThreadingHTTPServer):
    daemon_threads = True
    allow_reuse_address = False

def main():
    server = RelayServer((BIND_HOST, BIND_PORT), RelayHandler)
    server.socket = SERVER_TLS.wrap_socket(
        server.socket, server_side=True
    )
    print("AI Defense Relay listening on %s:%s" %
          (BIND_HOST, BIND_PORT), flush=True)
    server.serve_forever()

if __name__ == "__main__":
    main()
PY
chown root:ai-defense-relay /opt/ai-defense-relay/relay.py
chmod 640 /opt/ai-defense-relay/relay.py
