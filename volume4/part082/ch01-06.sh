# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 1: Keeping Issuance and Revocation in the Audit Log
# Section: 1.5 Fixing It
# Run on: VM 230
# Script 6 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. FIX ISSUE ACTOR VALIDATION ====="
venv/bin/python - <<'PY'
from pathlib import Path

p = Path("app/services/api_tokens.py")
s = p.read_text()

old = '''    actor: str = "system",
):
    name = name.strip()
'''
new = '''    actor: str = "system",
):
    actor = _validate_actor(actor)
    name = name.strip()
'''
if old not in s:
    raise SystemExit("ISSUE_ACTOR_ANCHOR_NOT_FOUND")
s = s.replace(old, new, 1)

old_sql = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, 'api_token_issued', 'api_token', ?, ?)
            """,
            (created_at, actor, token_id, "API token issued"),
'''
new_sql = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES (?, ?, 'api_token_issued', 'api_token', ?)
            """,
            (created_at, actor, token_id),
'''
if old_sql not in s:
    raise SystemExit("ISSUE_AUDIT_SQL_NOT_FOUND")
s = s.replace(old_sql, new_sql, 1)

old_sql = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id, reason
            ) VALUES (?, ?, 'api_token_revoked', 'api_token', ?, ?)
            """,
            (now, actor, token_id, "API token revoked"),
'''
new_sql = '''            INSERT INTO audit_logs (
                occurred_at, actor, action, target_type, target_id
            ) VALUES (?, ?, 'api_token_revoked', 'api_token', ?)
            """,
            (now, actor, token_id),
'''
if old_sql not in s:
    raise SystemExit("REVOKE_AUDIT_SQL_NOT_FOUND")
s = s.replace(old_sql, new_sql, 1)

p.write_text(s)
print("TOKEN_SERVICE_FIX=APPLIED")

p = Path("tests/test_api_tokens.py")
s = p.read_text()

# Match the base audit_logs schema; reason is intentionally absent.
s = s.replace(
    '''                    target_id TEXT NOT NULL,
                    reason TEXT
''',
    '''                    target_id TEXT NOT NULL
''',
    1,
)

anchor = '''    def test_issue_writes_audit_without_secret(self):
'''
addition = '''    def test_issue_rejects_invalid_audit_actor(self):
        with self.assertRaises(ValueError):
            api_tokens.issue_token(
                "invalid-actor", {"recovery"}, 7, actor=" bad "
            )

        with api_tokens._connect() as conn:
            token_count = conn.execute(
                "SELECT COUNT(*) FROM api_tokens"
            ).fetchone()[0]
            audit_count = conn.execute(
                "SELECT COUNT(*) FROM audit_logs"
            ).fetchone()[0]

        self.assertEqual(token_count, 0)
        self.assertEqual(audit_count, 0)

'''
if anchor not in s:
    raise SystemExit("TEST_ACTOR_ANCHOR_NOT_FOUND")
s = s.replace(anchor, addition + anchor, 1)

p.write_text(s)
print("BASE_SCHEMA_TEST_AND_ACTOR_TEST=ADDED")
PY

PATCH_STATUS=$?
if [ "$PATCH_STATUS" -ne 0 ]; then
  echo "PATCH_EXIT=$PATCH_STATUS"
  exit "$PATCH_STATUS"
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m compileall -q app tests
echo "COMPILE_EXIT=$?"

echo
echo "===== 3. TOKEN TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_api_tokens -v
TOKEN_TEST_EXIT=$?
echo "TOKEN_TEST_EXIT=$TOKEN_TEST_EXIT"

echo
echo "===== 4. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
FULL_TEST_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_TEST_EXIT"

echo
echo "===== 5. RESULT ====="
echo "TOKEN_TEST_EXIT=$TOKEN_TEST_EXIT"
echo "FULL_TEST_EXIT=$FULL_TEST_EXIT"
