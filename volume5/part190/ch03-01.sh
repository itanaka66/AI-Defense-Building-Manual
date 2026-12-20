# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 190 — Chapter 3: Failure Cases
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
import os, sys, json, uuid, sqlite3, tempfile, subprocess, io, runpy, contextlib, shutil
from pathlib import Path

base = Path("/usr/local/libexec")
sys.path.insert(0, str(base))
import firewall_authorization_db as db
import firewall_authorization as auth

fd, db_path = tempfile.mkstemp(prefix="fw-inspect-errors-", suffix=".db", dir="/tmp")
os.close(fd)
tmp_executor = Path("/tmp/firewall-executor-errors-test")
shutil.copyfile(base / "firewall-executor", tmp_executor)
os.chmod(tmp_executor, 0o700)

original_db_path = db.DB_PATH
original_run = subprocess.run
original_lookup = db.lookup_execution_claim
original_stdin, original_stdout, original_argv = sys.stdin, sys.stdout, sys.argv[:]

try:
    db.DB_PATH = db_path
    con = sqlite3.connect(db_path)
    con.executescript("""
    CREATE TABLE operations (
      operation_id TEXT PRIMARY KEY, ip TEXT NOT NULL,
      created_at INTEGER NOT NULL, expires_at INTEGER NOT NULL,
      status TEXT NOT NULL, approval_id TEXT NOT NULL, audit_id TEXT NOT NULL,
      request_digest TEXT NOT NULL UNIQUE, authorization_jti TEXT NOT NULL UNIQUE
    );
    CREATE TABLE audit_events (
      event_id INTEGER PRIMARY KEY AUTOINCREMENT,
      operation_id TEXT NOT NULL REFERENCES operations(operation_id),
      event_type TEXT NOT NULL, event_at INTEGER NOT NULL,
      actor TEXT NOT NULL, details_json TEXT NOT NULL
    );
    """)
    con.close()

    now = int(__import__("time").time())
    op = str(uuid.uuid4())
    payload = {
      "version":1,"issuer":auth.ISSUER,"audience":auth.AUDIENCE,
      "operation_id":op,"jti":"b"*64,"approval_id":"test-a",
      "audit_id":"test-b","ip":"8.8.8.8","ttl":300,
      "issued_at":now,"token_expires_at":now+30,
      "block_expires_at":now+300,"effective_expires_at":now+300
    }
    registered = db.register_authorization(payload, now=now)
    digest = registered["request_digest"]
    db.claim_execution(op, digest, str(uuid.uuid4()), now=now)

    def invoke(mode, nft_json=None):
        def fake_run(args, **kwargs):
            if mode == "nft_exception":
                raise OSError("mock nft failure")
            if mode == "nft_nonzero":
                return subprocess.CompletedProcess(args, 1, "", "mock failure")
            return subprocess.CompletedProcess(args, 0, nft_json, "")
        subprocess.run = fake_run
        if mode == "db_exception":
            db.lookup_execution_claim = lambda *a: (_ for _ in ()).throw(RuntimeError("mock db failure"))
        else:
            db.lookup_execution_claim = original_lookup
        request = {"action":"inspect","operation_id":op,"request_digest":digest}
        class Input:
            def isatty(self): return False
            @property
            def buffer(self): return io.BytesIO(json.dumps(request).encode())
        sys.stdin, sys.stdout, sys.argv = Input(), io.StringIO(), [str(tmp_executor)]
        try:
            with contextlib.redirect_stdout(sys.stdout):
                try:
                    runpy.run_path(str(tmp_executor), run_name="__main__")
                    code = 0
                except SystemExit as exc:
                    code = exc.code if type(exc.code) is int else 0
            lines = sys.stdout.getvalue().strip().splitlines()
            return json.loads(lines[-1]), code
        finally:
            sys.stdin, sys.stdout, sys.argv = original_stdin, original_stdout, original_argv
            subprocess.run = original_run
            db.lookup_execution_claim = original_lookup

    cases = [
      ("db_exception","db_exception",None,"inspect_database_failed",4),
      ("nft_exception","nft_exception",None,"nft_execution_failed",4),
      ("nft_nonzero","nft_nonzero",None,"unavailable",0),
      ("invalid_json","normal","{bad json","nft_output_invalid",4),
      ("invalid_set_definition","normal",json.dumps({"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv6_addr","flags":["timeout"],"elem":[]}}]}),"nft_output_invalid",4),
      ("invalid_element_expiry","normal",json.dumps({"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[{"elem":{"val":"8.8.8.8","expires":True}}]}}]}),"nft_output_invalid",4),
      ("invalid_authorized_ip","normal",json.dumps({"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[]}}]}),"nft_output_invalid",4)
    ]
    for name, mode, nft_json, expected_error, expected_code in cases:
        if name == "invalid_authorized_ip":
            con = sqlite3.connect(db_path)
            con.execute("UPDATE operations SET ip=? WHERE operation_id=?", ("192.168.1.1", op))
            con.commit()
            con.close()
        result, code = invoke(mode, nft_json)
        actual = result.get("error") or result.get("firewall_state")
        assert actual == expected_error and code == expected_code, (name,result,code)
        print(name + "=PASS")

    print("production_db_touched=NO")
    print("real_nft_invoked=NO")
    print("executor_source_modified=NO")
finally:
    db.DB_PATH = original_db_path
    db.lookup_execution_claim = original_lookup
    subprocess.run = original_run
    sys.stdin, sys.stdout, sys.argv = original_stdin, original_stdout, original_argv
    try: os.unlink(db_path)
    except FileNotFoundError: pass
    try: tmp_executor.unlink()
    except FileNotFoundError: pass
'
