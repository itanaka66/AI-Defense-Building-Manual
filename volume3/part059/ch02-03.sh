# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 2: Issuing a Token
# Section: 2.3 Checking the Issued Token
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISSUED TOKEN READ-ONLY VERIFICATION ====="

./venv/bin/python - <<'PY'
import hashlib
import json
import os
import sqlite3
from pathlib import Path

token_id = "edcdfc1bfba5683c76c590fd41377ce7"
token_path = Path("/root/ai-defense-client.token")
db_path = "/opt/ai-defense-manager/data/ai-defense.db"

file_ok = False
db_ok = False
hash_ok = False

try:
    st = token_path.lstat()
    file_ok = (
        token_path.is_file()
        and not token_path.is_symlink()
        and st.st_uid == 0
        and (st.st_mode & 0o777) == 0o600
    )
    raw = token_path.read_text(encoding="ascii").strip()
    parts = raw.split(".", 1)
    format_ok = len(parts) == 2 and parts[0] == token_id
    if format_ok:
        secret_hash = hashlib.sha256(parts[1].encode("ascii")).hexdigest()
    else:
        secret_hash = ""
except Exception:
    format_ok = False
    secret_hash = ""

try:
    uri = "file:" + db_path + "?mode=ro"
    with sqlite3.connect(uri, uri=True) as conn:
        conn.row_factory = sqlite3.Row
        row = conn.execute(
            """
            SELECT token_id, secret_hash, name, scopes,
                   created_at, expires_at, revoked_at
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

    if row:
        db_ok = (
            row["name"] == "ai-defense-client"
            and row["revoked_at"] is None
        )
        hash_ok = (
            len(secret_hash) == 64
            and secret_hash == row["secret_hash"]
        )
        scopes = json.loads(row["scopes"])
        scopes_ok = (
            isinstance(scopes, list)
            and set(scopes) == {"read", "analyze"}
            and all(isinstance(x, str) for x in scopes)
        )
        expiry_ok = row["expires_at"] is not None
    else:
        scopes_ok = expiry_ok = False
except Exception:
    db_ok = hash_ok = scopes_ok = expiry_ok = False

print("TOKEN_FILE_OWNER_MODE_OK=", file_ok)
print("TOKEN_FILE_FORMAT_OK=", format_ok)
print("DATABASE_RECORD_EXISTS=", db_ok)
print("SECRET_HASH_MATCHES_FILE=", hash_ok)
print("SCOPES_READ_ANALYZE_ONLY=", scopes_ok)
print("EXPIRY_CONFIGURED=", expiry_ok)
print("TOKEN_VALUE_DISPLAYED=NO")
print("DATABASE_MODIFIED=NO")
print("TOKEN_REISSUED=NO")
print("SERVICE_RESTARTED=NO")

if all((file_ok, format_ok, db_ok, hash_ok, scopes_ok, expiry_ok)):
    print("TOKEN_VERIFICATION=PASS")
else:
    print("TOKEN_VERIFICATION=FAIL")
PY
