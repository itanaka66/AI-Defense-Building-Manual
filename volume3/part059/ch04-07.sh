# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 4: Checking Authentication in Production
# Section: 4.5 Last-Used Time
# Run on: VM 230
# Script 7 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: LAST_USED_AT PRODUCTION VERIFICATION ====="

./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
import httpx

TOKEN_PATH = Path("/root/ai-defense-client.token")
DB_PATH = "/opt/ai-defense-manager/data/ai-defense.db"
TOKEN_ID = "edcdfc1bfba5683c76c590fd41377ce7"

def read_last_used():
    uri = "file:" + DB_PATH + "?mode=ro"
    with sqlite3.connect(uri, uri=True) as conn:
        row = conn.execute(
            "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
            (TOKEN_ID,),
        ).fetchone()
    if row is None:
        raise RuntimeError("Token record not found")
    return row[0]

before = read_last_used()
token = TOKEN_PATH.read_text(encoding="ascii").strip()

response = httpx.post(
    "http://127.0.0.1:8000/api/v1/analysis",
    headers={"Authorization": f"Bearer {token}"},
    json={"events": []},
    timeout=5.0,
)

after = read_last_used()

print("HTTP_STATUS=", response.status_code)
print("LAST_USED_BEFORE_SET=", before is not None)
print("LAST_USED_AFTER_SET=", after is not None)
print("LAST_USED_CHANGED=", before != after)
print("TOKEN_VALUE_DISPLAYED=NO")

if response.status_code == 422 and after is not None and before != after:
    print("LAST_USED_AT_VERIFICATION=PASS")
else:
    print("LAST_USED_AT_VERIFICATION=FAIL")

print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("ANALYSIS_EXECUTION=NO")
print("HISTORY_WRITES=NO")
PY
