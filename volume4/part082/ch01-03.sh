# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 1: Keeping Issuance and Revocation in the Audit Log
# Section: 1.3 Implementing It
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY TOKEN AUDIT IMPLEMENTATION ====="
venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/api_tokens.py")
s = p.read_text()

s = s.replace(
    'def issue_token(name: str, scopes: set[str], expires_in_days: int):',
    '''def _validate_actor(actor: str) -> str:
    if (
        not isinstance(actor, str)
        or not actor
        or len(actor) > 128
        or actor.strip() != actor
        or any(ord(ch) < 32 or ord(ch) == 127 for ch in actor)
    ):
        raise ValueError("Invalid token audit actor")
    return actor


def issue_token(
    name: str,
    scopes: set[str],
    expires_in_days: int,
    actor: str = "system",
):'''
)
s = s.replace(
    '    name = name.strip()\\n\\n    if not name or len(name) > 64:',
    '    name = name.strip()\\n    actor = _validate_actor(actor)\\n\\n    if not name or len(name) > 64:',
    1
)
s = s.replace(
    '''        conn.execute(
            """
            INSERT INTO api_tokens (
                token_id, secret_hash, name, scopes,
                created_at, expires_at
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                token_id,
                secret_hash,
                name,
                json.dumps(sorted(scopes), separators=(",", ":")),
                created_at,
                expires_at,
            ),
        )

    return token_id, plaintext_token


def revoke_token(token_id: str) -> bool:''',
    '''        conn.execute(
            """
            INSERT INTO api_tokens (
                token_id, secret_hash, name, scopes,
                created_at, expires_at
            ) VALUES (?, ?, ?, ?, ?, ?)
            """,
            (
                token_id,
                secret_hash,
                name,
                json.dumps(sorted(scopes), separators=(",", ":")),
                created_at,
                expires_at,
            ),
        )
        conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, 'api_token_issued', 'api_token', ?, ?)
            """,
            (created_at, actor, token_id, "API token issued"),
        )

    return token_id, plaintext_token


def revoke_token(token_id: str, actor: str = "system") -> bool:''',
    1
)
s = s.replace(
    '''    if not TOKEN_ID_PATTERN.fullmatch(token_id):
        raise ValueError("Invalid token ID")

    now = datetime.now(timezone.utc).isoformat()
    with _connect() as conn:
        cursor = conn.execute(''',
    '''    if not TOKEN_ID_PATTERN.fullmatch(token_id):
        raise ValueError("Invalid token ID")
    actor = _validate_actor(actor)

    now = datetime.now(timezone.utc).isoformat()
    with _connect() as conn:
        cursor = conn.execute(''',
    1
)
s = s.replace(
    '''            (now, token_id),
        )
        return cursor.rowcount == 1


def list_tokens():''',
    '''            (now, token_id),
        )
        if cursor.rowcount != 1:
            return False

        conn.execute(
            """
            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, 'api_token_revoked', 'api_token', ?, ?)
            """,
            (now, actor, token_id, "API token revoked"),
        )
        return True


def list_tokens():''',
    1
)

if "api_token_issued" not in s or "api_token_revoked" not in s:
    raise SystemExit("PATCH_FAILED: token audit insertion missing")

p.write_text(s)
print("TOKEN_SERVICE_PATCH=APPLIED")

p = Path("app/cli/api_tokens.py")
s = p.read_text()
s = s.replace(
    '''        if args.command == "issue":
            scopes = {''',
    '''        actor = f"uid:{os.geteuid()}"

        if args.command == "issue":
            scopes = {''',
    1
)
s = s.replace(
    '''                args.expires_in_days,
            )

            try:
                _write_token_file(plaintext, args.output)
            except Exception:
                revoke_token(token_id)''',
    '''                args.expires_in_days,
                actor=actor,
            )

            try:
                _write_token_file(plaintext, args.output)
            except Exception:
                revoke_token(token_id, actor=actor)''',
    1
)
s = s.replace(
    'changed = revoke_token(args.token_id)',
    'changed = revoke_token(args.token_id, actor=actor)',
    1
)
p.write_text(s)
print("TOKEN_CLI_PATCH=APPLIED")
PY

PATCH_STATUS=$?
if [ "$PATCH_STATUS" -ne 0 ]; then
  echo "PATCH_FAILED"
  exit "$PATCH_STATUS"
fi

echo
echo "===== 2. PATCH TEST DATABASE SETUP ====="
venv/bin/python - <<'PY'
from pathlib import Path

p = Path("tests/test_api_tokens.py")
s = p.read_text()

old = '''        api_tokens.initialize_api_token_store()

    def tearDown(self):'''
new = '''        api_tokens.initialize_api_token_store()
        with api_tokens._connect() as conn:
            conn.execute("""
                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL,
                    reason TEXT
                )
            """)

    def tearDown(self):'''

if old not in s:
    raise SystemExit("TEST_SETUP_ANCHOR_NOT_FOUND")
s = s.replace(old, new, 1)

anchor = '''    def test_revoked_token_is_visible_as_revoked_without_secret(self):'''
addition = '''    def test_issue_writes_audit_without_secret(self):
        token_id, token = api_tokens.issue_token(
            "audit-test", {"recovery"}, 7, actor="uid:0"
        )
        with api_tokens._connect() as conn:
            row = conn.execute(
                "SELECT actor, action, target_type, target_id, reason "
                "FROM audit_logs"
            ).fetchone()

        self.assertEqual(row["actor"], "uid:0")
        self.assertEqual(row["action"], "api_token_issued")
        self.assertEqual(row["target_type"], "api_token")
        self.assertEqual(row["target_id"], token_id)
        self.assertNotIn(token, str(tuple(row)))

    def test_revoke_writes_audit_once(self):
        token_id, _ = self.issue()
        self.assertTrue(api_tokens.revoke_token(token_id, actor="uid:0"))
        self.assertFalse(api_tokens.revoke_token(token_id, actor="uid:0"))

        with api_tokens._connect() as conn:
            rows = conn.execute(
                "SELECT actor, action, target_id FROM audit_logs "
                "WHERE action = 'api_token_revoked'"
            ).fetchall()

        self.assertEqual(len(rows), 1)
        self.assertEqual(rows[0]["actor"], "uid:0")
        self.assertEqual(rows[0]["target_id"], token_id)

    def test_issue_rolls_back_when_audit_insert_fails(self):
        with api_tokens._connect() as conn:
            conn.execute("DROP TABLE audit_logs")

        with self.assertRaises(Exception):
            api_tokens.issue_token("rollback-test", {"recovery"}, 7)

        with api_tokens._connect() as conn:
            count = conn.execute(
                "SELECT COUNT(*) FROM api_tokens"
            ).fetchone()[0]

        self.assertEqual(count, 0)

'''
if anchor not in s:
    raise SystemExit("TEST_METHOD_ANCHOR_NOT_FOUND")
s = s.replace(anchor, addition + anchor, 1)
p.write_text(s)
print("TOKEN_AUDIT_TESTS=ADDED")
PY

PATCH_STATUS=$?
if [ "$PATCH_STATUS" -ne 0 ]; then
  echo "TEST_PATCH_FAILED"
  exit "$PATCH_STATUS"
fi

echo
echo "===== 3. COMPILE CHECK ====="
venv/bin/python -m compileall -q app tests
echo "COMPILE_EXIT=$?"

echo
echo "===== 4. TOKEN TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_api_tokens -v
TOKEN_TEST_STATUS=$?
echo "TOKEN_TEST_EXIT=$TOKEN_TEST_STATUS"

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
FULL_TEST_STATUS=$?
echo "FULL_TEST_EXIT=$FULL_TEST_STATUS"

echo
echo "===== 6. FINAL STATUS ====="
echo "TOKEN_TEST_EXIT=$TOKEN_TEST_STATUS"
echo "FULL_TEST_EXIT=$FULL_TEST_STATUS"
