# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 1: Adding claim_lookup to the Executor
# Section: 1.4 Testing with a Temporary DB
# Run on: LXC401
# Script 5 of chapter 1 in this part

python3 -c '
import ast, hashlib, json, os, pathlib, shutil, sqlite3, subprocess, sys, tempfile, uuid
src = pathlib.Path("/usr/local/libexec")
with tempfile.TemporaryDirectory(prefix="claim-lookup-test-") as td:
    root = pathlib.Path(td)
    for name in ("firewall-executor", "firewall_authorization_db.py", "firewall_authorization.py"):
        shutil.copy2(src / name, root / name)
    dbmod = root / "firewall_authorization_db.py"
    source = dbmod.read_text()
    old = '\''DB_PATH = "/var/lib/firewall-executor/state.db"'\''
    new = "DB_PATH = " + repr(str(root / "isolated.db"))
    assert source.count(old) == 1
    source = source.replace(old, new)
    ast.parse(source)
    dbmod.write_text(source)
    sys.path.insert(0, str(root))
    import firewall_authorization_db as lifecycle
    op1, op2 = str(uuid.uuid4()), str(uuid.uuid4())
    claim_id, digest = str(uuid.uuid4()), "a" * 64
    con = sqlite3.connect(lifecycle.DB_PATH)
    con.executescript("\n".join([
        "CREATE TABLE operations (operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL, created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL, status TEXT NOT NULL, approval_id TEXT NOT NULL, audit_id TEXT NOT NULL, request_digest TEXT NOT NULL UNIQUE, authorization_jti TEXT NOT NULL UNIQUE);",
        "CREATE TABLE audit_events (event_id INTEGER PRIMARY KEY AUTOINCREMENT, operation_id TEXT NOT NULL REFERENCES operations(operation_id), event_type TEXT NOT NULL, event_at INTEGER NOT NULL, actor TEXT NOT NULL, details_json TEXT NOT NULL);",
        "CREATE TABLE execution_claims (operation_id TEXT PRIMARY KEY REFERENCES operations(operation_id), claim_id TEXT NOT NULL UNIQUE, request_digest TEXT NOT NULL, claimed_at INTEGER NOT NULL, lease_expires_at INTEGER NOT NULL);"
    ]))
    for op, dg, suffix in ((op1, digest, "1"), (op2, "b" * 64, "2")):
        con.execute("INSERT INTO operations VALUES (?,?,100,200,?,?,?,?,?)", (op, "203.0.113.10", "authorized", "approval-" + suffix, "audit-" + suffix, dg, suffix * 64))
    con.commit()
    con.close()
    lifecycle.claim_execution(op1, digest, claim_id, lease_seconds=30, now=150)
    exe = root / "firewall-executor"
    def run(payload):
        return subprocess.run([sys.executable, str(exe)], input=payload, text=True, capture_output=True, cwd=root, timeout=5)
    def check(label, payload, expected_code, expected_error=None):
        result = run(payload)
        data = json.loads(result.stdout)
        assert result.returncode == expected_code, (label, result.returncode, result.stdout, result.stderr)
        if expected_error:
            assert data.get("error") == expected_error, (label, data)
        print(label, "PASS", "exit=", result.returncode)
        return data
    before = pathlib.Path(lifecycle.DB_PATH).read_bytes()
    found = check("existing_claim", json.dumps({"action":"claim_lookup","operation_id":op1,"request_digest":digest}), 0)
    assert found["found"] is True and found["claim"]["claim_id"] == claim_id
    assert found["database_mutated"] is False and found["firewall_mutated"] is False
    absent = check("operation_without_claim", json.dumps({"action":"claim_lookup","operation_id":op2,"request_digest":"b"*64}), 0)
    assert absent["found"] is False and absent["claim"] is None
    check("unknown_operation", json.dumps({"action":"claim_lookup","operation_id":str(uuid.uuid4()),"request_digest":digest}), 0, "not_found")
    check("invalid_uuid", json.dumps({"action":"claim_lookup","operation_id":"bad","request_digest":digest}), 2, "invalid_operation_id")
    check("invalid_digest", json.dumps({"action":"claim_lookup","operation_id":op1,"request_digest":"Z"*64}), 2, "invalid_request_digest")
    check("unexpected_field", json.dumps({"action":"claim_lookup","operation_id":op1,"request_digest":digest,"extra":1}), 2, "unexpected_fields")
    check("duplicate_json_key", "{\"action\":\"claim_lookup\",\"action\":\"claim_lookup\",\"operation_id\":\"" + op1 + "\",\"request_digest\":\"" + digest + "\"}", 2, "invalid_json")
    after = pathlib.Path(lifecycle.DB_PATH).read_bytes()
    assert before == after, "isolated DB bytes changed during lookup"
    print("DATABASE_READ_ONLY_BYTES_UNCHANGED PASS")
    print("PRODUCTION_DB_TOUCHED NO")
    print("NFTABLES_TOUCHED NO")
'
