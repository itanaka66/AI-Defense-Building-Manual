# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 190 — Chapter 1: Three Normal Cases
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import os, sys, json, time, uuid, sqlite3, tempfile, subprocess, contextlib, io, runpy
from pathlib import Path

base = Path("/usr/local/libexec")
sys.path.insert(0, str(base))
import firewall_authorization_db as db
import firewall_authorization as auth

fd, db_path = tempfile.mkstemp(prefix="fw-inspect-test-", suffix=".db", dir="/tmp")
os.close(fd)
executor_path = base / "firewall-executor"
source = executor_path.read_text()
tmp_executor = Path("/tmp/firewall-executor-inspect-test")
tmp_executor.write_text(source)
os.chmod(tmp_executor, 0o700)

original_db_path = db.DB_PATH
original_run = subprocess.run
original_argv = sys.argv[:]
original_stdin = sys.stdin
original_stdout = sys.stdout

def nft_result(payload):
    return subprocess.CompletedProcess(args=[], returncode=0, stdout=json.dumps(payload), stderr="")

try:
    db.DB_PATH = db_path
    con = sqlite3.connect(db_path)
    con.executescript("""
    CREATE TABLE operations (
      operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL,
      created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL,
      status TEXT NOT NULL CHECK(status IN
      ("authorized","active","expired","failed","recovery_required","revoked")),
      approval_id TEXT NOT NULL, audit_id TEXT NOT NULL,
      request_digest TEXT NOT NULL UNIQUE, authorization_jti TEXT NOT NULL UNIQUE,
      CHECK(expires_at > created_at)
    );
    CREATE TABLE audit_events (
      event_id INTEGER PRIMARY KEY AUTOINCREMENT,
      operation_id TEXT NOT NULL REFERENCES operations(operation_id),
      event_type TEXT NOT NULL, event_at INTEGER NOT NULL,
      actor TEXT NOT NULL, details_json TEXT NOT NULL CHECK(json_valid(details_json))
    );
    """)
    con.close()

    now = int(time.time())
    op_id = str(uuid.uuid4())
    payload = {
      "version": 1, "issuer": auth.ISSUER, "audience": auth.AUDIENCE,
      "operation_id": op_id, "jti": "a" * 64,
      "approval_id": "test-approval", "audit_id": "test-audit",
      "ip": "8.8.8.8", "ttl": 300, "issued_at": now,
      "token_expires_at": now + 30, "block_expires_at": now + 300,
      "effective_expires_at": now + 300
    }
    registered = db.register_authorization(payload, now=now)
    digest = registered["request_digest"]
    db.claim_execution(op_id, digest, str(uuid.uuid4()), lease_seconds=30, now=now)

    def invoke(nft_json):
        def fake_run(args, **kwargs):
            if args and args[0] == "/usr/sbin/nft":
                return nft_result(nft_json)
            raise AssertionError("unexpected subprocess invocation")
        subprocess.run = fake_run
        request = {"action":"inspect","operation_id":op_id,"request_digest":digest}
        class Input:
            def isatty(self): return False
            @property
            def buffer(self): return io.BytesIO(json.dumps(request).encode())
        sys.stdin = Input()
        sys.stdout = io.StringIO()
        sys.argv = [str(tmp_executor)]
        try:
            with contextlib.redirect_stdout(sys.stdout):
                try:
                    runpy.run_path(str(tmp_executor), run_name="__main__")
                except SystemExit:
                    pass
            raw = sys.stdout.getvalue().strip().splitlines()[-1]
            return json.loads(raw)
        finally:
            sys.stdin = original_stdin
            sys.stdout = original_stdout
            subprocess.run = original_run

    absent = {"nftables":[]}
    r1 = invoke(absent)
    assert r1.get("firewall_state") == "set_absent", r1
    assert r1.get("authorization_state") == "active", r1
    assert r1.get("claim_state") == "active", r1
    assert r1.get("mutated") is False, r1
    print("inspect_set_absent=PASS")

    set_base = {"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"]}
    r2 = invoke({"nftables":[{"set":dict(set_base, elem=[])}]})
    assert r2.get("firewall_state") == "set_present" and r2.get("set_membership") is False, r2
    assert r2.get("mutated") is False, r2
    print("inspect_set_present_no_match=PASS")

    r3 = invoke({"nftables":[{"set":dict(set_base, elem=[{"elem":{"val":"8.8.8.8","expires":120}}])}]})
    assert r3.get("firewall_state") == "set_present" and r3.get("set_membership") is True, r3
    assert r3.get("effective_blocked") is None and r3.get("mutated") is False, r3
    print("inspect_set_present_match=PASS")

    con = sqlite3.connect(db_path)
    integrity = con.execute("PRAGMA integrity_check").fetchone()[0]
    audit_count = con.execute("SELECT count(*) FROM audit_events").fetchone()[0]
    con.close()
    assert integrity == "ok" and audit_count == 2
    print("isolated_db_integrity=PASS")
    print("isolated_audit_events=" + str(audit_count))
    print("production_db_touched=NO")
    print("real_nft_invoked=NO")
    print("executor_source_modified=NO")
finally:
    db.DB_PATH = original_db_path
    subprocess.run = original_run
    sys.argv = original_argv
    sys.stdin = original_stdin
    sys.stdout = original_stdout
    try: os.unlink(db_path)
    except FileNotFoundError: pass
    try: tmp_executor.unlink()
    except FileNotFoundError: pass
'
