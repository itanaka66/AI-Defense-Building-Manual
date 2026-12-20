# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 1: Running the Flow with Temporary Keys
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import sys, os, json, time, uuid, base64, hashlib, sqlite3, tempfile
from pathlib import Path
sys.path.insert(0, "/usr/local/libexec")
import firewall_authorization as verifier
import firewall_authorization_db as db
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PrivateKey
from cryptography.hazmat.primitives import serialization

now = int(time.time())
ttl = 300
payload = {
    "version": 1,
    "issuer": verifier.ISSUER,
    "audience": verifier.AUDIENCE,
    "operation_id": str(uuid.uuid4()),
    "jti": hashlib.sha256(uuid.uuid4().bytes).hexdigest(),
    "approval_id": "integration-test-approval",
    "audit_id": "integration-test-audit",
    "ip": "8.8.8.8",
    "ttl": ttl,
    "issued_at": now,
    "token_expires_at": now + 30,
    "block_expires_at": now + ttl
}
private_key = Ed25519PrivateKey.generate()
signature = private_key.sign(verifier.DOMAIN + verifier.canonical_json(payload))
envelope = {
    "payload": payload,
    "signature": base64.b64encode(signature).decode("ascii")
}
raw = json.dumps(envelope, separators=(",", ":"), ensure_ascii=False).encode("utf-8")

with tempfile.TemporaryDirectory(prefix="fw-auth-e2e-") as td:
    td = Path(td)
    pub = private_key.public_key().public_bytes(
        serialization.Encoding.Raw, serialization.PublicFormat.Raw
    )
    key_path = td / "test-public.key"
    key_path.write_bytes(pub)
    verifier.PUBLIC_KEY_PATH = str(key_path)

    db_path = td / "test-state.db"
    conn = sqlite3.connect(db_path)
    conn.executescript("""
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
    CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL);
    """)
    conn.close()
    db.DB_PATH = str(db_path)

    verified = verifier.verify_token(raw, now=now)
    print("signature_verification=PASS")
    registered = db.register_authorization(verified, now=now)
    print("initial_registration="+registered["status"].upper())
    retry = db.register_authorization(verified, now=now)
    print("idempotent_retry="+("PASS" if retry == registered else "FAIL"))

    found = db.lookup_authorization(
        payload["operation_id"], registered["request_digest"]
    )
    print("lookup_match="+("PASS" if found is not None and found["status"] == "authorized" else "FAIL"))

    audit = sqlite3.connect(db_path).execute(
        "SELECT event_type,actor FROM audit_events"
    ).fetchall()
    print("audit_record="+("PASS" if audit == [("authorization_registered", db.ACTOR)] else "FAIL"))

    tampered = dict(payload)
    tampered["approval_id"] = "tampered-approval"
    bad_envelope = {
        "payload": tampered,
        "signature": envelope["signature"]
    }
    try:
        verifier.verify_token(
            json.dumps(bad_envelope, separators=(",", ":")).encode("utf-8"),
            now=now
        )
        print("tampered_payload=FAIL_ACCEPTED")
    except verifier.AuthorizationError as exc:
        print("tampered_payload=REJECT:"+str(exc))

    print("temporary_test_database="+str(db_path))
'
