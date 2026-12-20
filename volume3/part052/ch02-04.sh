# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 52 — Chapter 2: Investigating the 502
# Section: 2.4 Checking with Real Alerts Without Looking at Values
# Run on: VM 220
# Script 4 of chapter 2 in this part

echo "===== VM220: APPROVED PRIVATE ALERT SANITIZATION TEST ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import os
import sys
import json
import ssl
import base64
import importlib.util
import subprocess
import urllib.request
import urllib.error
from pathlib import Path
from collections import Counter

# systemd credential directory
pid = subprocess.check_output(
    ["systemctl", "show", "ai-defense-relay.service",
     "-p", "MainPID", "--value"], text=True
).strip()

env = Path(f"/proc/{pid}/environ").read_bytes().split(b"\0")
cred_dir = next(
    x.split(b"=", 1)[1].decode()
    for x in env if x.startswith(b"CREDENTIALS_DIRECTORY=")
)
os.environ["CREDENTIALS_DIRECTORY"] = cred_dir

# Load the actual Relay sanitizer without starting its HTTP server.
spec = importlib.util.spec_from_file_location(
    "relay_audit_module", "/opt/ai-defense-relay/relay.py"
)
relay = importlib.util.module_from_spec(spec)
sys.modules[spec.name] = relay
spec.loader.exec_module(relay)

password = (Path(cred_dir) / "indexer-password").read_bytes().strip()
auth = base64.b64encode(
    b"ai-defense-reader:" + password
).decode()

query = {
    "size": 10,
    "track_total_hits": False,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": list(relay.ALLOWED_FIELDS),
    "query": {
        "range": {
            "timestamp": {"gte": "now-15m"}
        }
    }
}

ctx = ssl.create_default_context(
    cafile=str(Path(cred_dir) / "indexer-ca")
)

req = urllib.request.Request(
    relay.INDEXER_URL,
    data=json.dumps(query).encode("utf-8"),
    headers={
        "Authorization": "Basic " + auth,
        "Content-Type": "application/json",
        "Accept": "application/json",
    },
    method="POST",
)

print("QUERY_LIMIT=10")
print("QUERY_WINDOW_MINUTES=15")
print("SOURCE_FIELDS_COUNT=", len(relay.ALLOWED_FIELDS))

try:
    with urllib.request.urlopen(req, context=ctx, timeout=15) as response:
        raw = response.read(2 * 1024 * 1024 + 1)
        print("INDEXER_HTTP_STATUS=", response.status)

    if len(raw) > 2 * 1024 * 1024:
        print("RESULT=RESPONSE_TOO_LARGE")
    else:
        data = json.loads(raw)
        hits_container = data.get("hits", {})
        hits = hits_container.get("hits", [])

        print("TIMED_OUT=", data.get("timed_out"))
        print("SHARD_FAILURES=",
              data.get("_shards", {}).get("failed"))
        print("HIT_CONTAINER_TYPE=", type(hits).__name__)
        print("RAW_HIT_COUNT=", len(hits))

        source_types = Counter()
        field_types = {f: Counter() for f in relay.ALLOWED_FIELDS}
        sanitized_ok = 0
        sanitized_rejected = 0
        sanitizer_exceptions = Counter()
        non_dict_hits = 0
        non_dict_sources = 0

        for hit in hits:
            if not isinstance(hit, dict):
                non_dict_hits += 1
                continue

            source = hit.get("_source")
            source_types[type(source).__name__] += 1

            if not isinstance(source, dict):
                non_dict_sources += 1
                continue

            for field in relay.ALLOWED_FIELDS:
                value = source
                for part in field.split("."):
                    if not isinstance(value, dict):
                        value = None
                        break
                    value = value.get(part)

                if value is not None:
                    field_types[field][type(value).__name__] += 1

            try:
                result = relay.sanitize_alert(source)
                if result is None:
                    sanitized_rejected += 1
                else:
                    sanitized_ok += 1
            except Exception as exc:
                sanitizer_exceptions[type(exc).__name__] += 1

        print("SOURCE_TYPES=", dict(source_types))
        print("NON_DICT_HITS=", non_dict_hits)
        print("NON_DICT_SOURCES=", non_dict_sources)
        print("SANITIZED_ACCEPTED=", sanitized_ok)
        print("SANITIZED_REJECTED=", sanitized_rejected)
        print("SANITIZER_EXCEPTION_TYPES=", dict(sanitizer_exceptions))

        print("--- ALLOWED FIELD VALUE TYPES ONLY ---")
        for field in relay.ALLOWED_FIELDS:
            print(field, dict(field_types[field]))

        print("--- RESPONSE STRUCTURE ---")
        print("TOP_LEVEL_TYPE=", type(data).__name__)
        print("HITS_TYPE=", type(hits_container).__name__)

except urllib.error.HTTPError as exc:
    print("INDEXER_HTTP_STATUS=", exc.code)
    print("INDEXER_ERROR_BODY_DISPLAYED=NO")
except Exception as exc:
    print("TEST_EXCEPTION_TYPE=", type(exc).__name__)

print("\nALERT_VALUES_DISPLAYED=NO")
print("PASSWORD_DISPLAYED=NO")
print("DATABASE_WRITES=NO")
print("OLLAMA_REQUESTED=NO")
print("CONFIGURATION_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
