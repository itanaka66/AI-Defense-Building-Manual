# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 24 — Chapter 3: Is It Set Through Another Path?
# Section: 3.1 Data Streams
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import json
import ssl
import urllib.request
import urllib.error

ctx = ssl.create_default_context(cafile="/etc/wazuh-indexer/certs/root-ca.pem")
ctx.load_cert_chain(
    certfile="/etc/wazuh-indexer/certs/admin.pem",
    keyfile="/etc/wazuh-indexer/certs/admin-key.pem"
)

for path in ("/_data_stream", "/_cat/data_streams?format=json"):
    req = urllib.request.Request("https://127.0.0.1:9200" + path)
    try:
        with urllib.request.urlopen(req, context=ctx, timeout=10) as r:
            data = json.loads(r.read())
            if path == "/_data_stream":
                names = [x.get("name") for x in data.get("data_streams", [])]
            else:
                names = [x.get("name") for x in data]
            print(path, "HTTP", r.status)
            print("DATA_STREAM_NAMES:", names)
    except urllib.error.HTTPError as e:
        print(path, "HTTP", e.code)
    except Exception as e:
        print(path, "ERROR:", type(e).__name__)
PY
