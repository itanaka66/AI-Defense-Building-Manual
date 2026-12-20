# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 210 — Chapter 2: Adding the Tests First
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path
import json

path = Path("tests/test_firewall_execution_claim_gate.py")
source = path.read_text()

source = source.replace(
    "import sqlite3\n",
    "import json\nimport sqlite3\n",
    1,
)

old = '''        now_text = str(time.time())
        conn.execute(
            """
            INSERT INTO firewall_authorization_outbox (
                operation_id, execution_id, jti, token, request_digest,
                status, created_at, registered_at
            ) VALUES (?, ?, ?, ?, ?, 'registered', ?, ?)
            """,
            (
                self.execution_id, self.execution_id, "b" * 64,
                "test-token", self.digest, now_text, now_text,
            ),
        )
'''
new = '''        now_text = str(time.time())
        authorization_response = json.dumps({
            "ok": True,
            "action": "authorize",
            "operation_id": self.execution_id,
            "status": "authorized",
            "expires_at": int(time.time()) + 600,
            "request_digest": self.digest,
            "mutated": False,
        }, separators=(",", ":"))
        conn.execute(
            """
            INSERT INTO firewall_authorization_outbox (
                operation_id, execution_id, jti, token, request_digest,
                status, created_at, registered_at, response_json
            ) VALUES (?, ?, ?, ?, ?, 'registered', ?, ?, ?)
            """,
            (
                self.execution_id, self.execution_id, "b" * 64,
                "test-token", self.digest, now_text, now_text,
                authorization_response,
            ),
        )
'''
if source.count(old) != 1:
    raise SystemExit("Authorization fixture replacement target mismatch")
source = source.replace(old, new, 1)

insert_before = '''    def test_valid_claim_starts_execution(self):
'''
tests = '''    def _update_authorization_response(self, response_json):
        conn = sqlite3.connect(self.db_path)
        conn.execute(
            "UPDATE firewall_authorization_outbox SET response_json = ? "
            "WHERE operation_id = ?",
            (response_json, self.execution_id),
        )
        conn.commit()
        conn.close()

    def test_invalid_authorization_json_is_rejected(self):
        self._mark_valid_claim()
        self._update_authorization_response("{")
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_duplicate_authorization_json_key_is_rejected(self):
        self._mark_valid_claim()
        response = (
            '{"ok":true,"ok":true,"action":"authorize",'
            f'"operation_id":"{self.execution_id}",'
            '"status":"authorized","expires_at":9999999999,'
            f'"request_digest":"{self.digest}","mutated":false}}'
        )
        self._update_authorization_response(response)
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_authorization_operation_id_mismatch_is_rejected(self):
        self._mark_valid_claim()
        response = json.dumps({
            "ok": True,
            "action": "authorize",
            "operation_id": str(uuid4()),
            "status": "authorized",
            "expires_at": int(time.time()) + 600,
            "request_digest": self.digest,
            "mutated": False,
        })
        self._update_authorization_response(response)
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_authorization_digest_mismatch_is_rejected(self):
        self._mark_valid_claim()
        response = json.dumps({
            "ok": True,
            "action": "authorize",
            "operation_id": self.execution_id,
            "status": "authorized",
            "expires_at": int(time.time()) + 600,
            "request_digest": "c" * 64,
            "mutated": False,
        })
        self._update_authorization_response(response)
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_expired_authorization_is_rejected(self):
        self._mark_valid_claim()
        response = json.dumps({
            "ok": True,
            "action": "authorize",
            "operation_id": self.execution_id,
            "status": "authorized",
            "expires_at": int(time.time()) - 1,
            "request_digest": self.digest,
            "mutated": False,
        })
        self._update_authorization_response(response)
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

    def test_claim_lease_exceeding_authorization_expiry_is_rejected(self):
        self._mark_valid_claim()
        response = json.dumps({
            "ok": True,
            "action": "authorize",
            "operation_id": self.execution_id,
            "status": "authorized",
            "expires_at": int(time.time()) + 10,
            "request_digest": self.digest,
            "mutated": False,
        })
        self._update_authorization_response(response)
        with self.assertRaises(ExecutionIntegrityError):
            self._start()
        self._assert_still_claimed()

'''
if source.count(insert_before) != 1:
    raise SystemExit("Test insertion target mismatch")
source = source.replace(insert_before, tests + insert_before, 1)

compile(source, str(path), "exec")
path.write_text(source)
print("test file updated; syntax validation passed")
PY
