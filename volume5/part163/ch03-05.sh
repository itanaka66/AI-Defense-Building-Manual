# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 3: Checking
# Section: 3.2 Integration Test with a Temporary Key and DB
# Run on: LXC401
# Script 5 of chapter 3 in this part

python3 - <<'PY'
import base64
import hashlib
import json
import os
import shutil
import sqlite3
import subprocess
import tempfile
import time
import uuid
from pathlib import Path

from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives import serialization

source = Path("/usr/local/libexec")
with tempfile.TemporaryDirectory(prefix="fw-auth-integration-") as td:
    root = Path(td)
    db = root / "state.db"
    pub = root / "authorization-ed25519.pub"

    executor = (source / "firewall-executor").read_text()
    verifier = (source / "firewall_authorization.py").read_text()
    registrar = (source / "firewall_authorization_db.py").read_text()

    verifier = verifier.replace(
        'PUBLIC_KEY_PATH = "/etc/firewall-executor/authorization-ed25519.pub"',
        f'PUBLIC_KEY_PATH = "{pub}"'
    )
    registrar = registrar.replace(
        'DB_PATH = "/var/lib/firewall-executor/state.db"',
        f'DB_PATH = "{db}"'
    )

    (root / "firewall-executor").write_text(executor)
    (root / "firewall_authorization.py").write_text(verifier)
    (root / "firewall_authorization_db.py").write_text(registrar)
    os.chmod(root / "firewall-executor", 0o755)
    os.chmod(root / "firewall_authorization.py", 0o600)
    os.chmod(root / "firewall_authorization_db.py", 0o600)

    con = sqlite3.connect(db)
    con.executescript("""
    CREATE TABLE operations (
        operation_id TEXT PRIMARY KEY,
        ip TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        status TEXT NOT NULL CHECK(status IN
            ("authorized","active","expired","failed","recovery_required","revoked")),
        approval_id TEXT NOT NULL,
        audit_id TEXT NOT NULL,
        request_digest TEXT NOT NULL UNIQUE,
        authorization_jti TEXT NOT NULL UNIQUE,
        CHECK(expires_at > created_at)
    );
    CREATE TABLE audit_events (
        event_id INTEGER PRIMARY KEY AUTOINCREMENT,
        operation_id TEXT NOT NULL REFERENCES operations(operation_id),
        event_type TEXT NOT NULL,
        event_at INTEGER NOT NULL,
        actor TEXT NOT NULL,
        details_json TEXT NOT NULL CHECK(json_valid(details_json))
    );
    """)
    con.close()

    private_key = Ed25519PrivateKey.generate()
    public_bytes = private_key.public_key().public_bytes(
        serialization.Encoding.Raw,
        serialization.PublicFormat.Raw
    )
    pub.write_bytes(public_bytes)

    now = int(time.time())
    payload = {
        "version": 1,
        "issuer": "vm230-ai-defense-manager",
        "audience": "lxc401-firewall-executor",
        "operation_id": str(uuid.uuid4()),
        "jti": hashlib.sha256(os.urandom(32)).hexdigest(),
        "approval_id": str(uuid.uuid4()),
        "audit_id": "test-audit-001",
        "ip": "1.1.1.1",
        "ttl": 300,
        "issued_at": now,
        "token_expires_at": now + 45,
        "block_expires_at": now + 300,
    }
    canonical = json.dumps(
        payload, sort_keys=True, separators=(",", ":"),
        ensure_ascii=False, allow_nan=False
    ).encode("utf-8")
    signature = private_key.sign(b"FWAUTH1\n" + canonical)
    token = json.dumps({
        "payload": payload,
        "signature": base64.b64encode(signature).decode("ascii")
    }, separators=(",", ":"))

    request = json.dumps({"action": "authorize", "token": token}).encode()

    for attempt in (1, 2):
        result = subprocess.run(
            [str(root / "firewall-executor")],
            input=request, capture_output=True, text=False,
            cwd=root, timeout=10
        )
        print(f"attempt_{attempt}_exit:", result.returncode)
        print(f"attempt_{attempt}_stdout:", result.stdout.decode().strip())
        if result.stderr:
            print(f"attempt_{attempt}_stderr:", result.stderr.decode().strip())

    con = sqlite3.connect(db)
    print("operations:", con.execute(
        "SELECT COUNT(*) FROM operations"
    ).fetchone()[0])
    print("audit_events:", con.execute(
        "SELECT COUNT(*) FROM audit_events"
    ).fetchone()[0])
    print("operation_status:", con.execute(
        "SELECT status FROM operations"
    ).fetchone()[0])
    print("audit_event_type:", con.execute(
        "SELECT event_type FROM audit_events"
    ).fetchone()[0])
    print("integrity:", con.execute("PRAGMA integrity_check").fetchone()[0])
    con.close()
PY
