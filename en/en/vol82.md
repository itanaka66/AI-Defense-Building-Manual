---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 82: Auditing Token Issuance and Revocation, and Testing the CLI"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 82 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 81 we built the `recovery` scope and the recovery API. Before issuing a token just for recovery, we check and strengthen token management itself.

1. Keep token issuance and revocation in the audit log in the same transaction
2. Do a final review of the whole token mechanism
3. Check with tests how the token-issuing CLI is built for safety

There are no changes to the production DB, no token issuance and no service restart.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

# Chapter 1: Keeping Issuance and Revocation in the Audit Log

## 1.1 Current Token Management

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN SERVICE ====="
sed -n '1,320p' app/services/api_tokens.py

echo
echo "===== 2. TOKEN AUTHENTICATION ====="
sed -n '1,320p' app/core/api_auth.py

echo
echo "===== 3. TOKEN CLI ====="
sed -n '1,320p' app/cli/api_tokens.py

echo
echo "===== 4. TOKEN API ROUTES ====="
find app/api -maxdepth 1 -type f -name '*token*' -print

echo
echo "===== 5. TOKEN AUDIT TESTS ====="
grep -R -nE 'issue|revoke|secret|token_hash|expires|audit|recovery' \
  tests/test_api_tokens.py tests/test_token* 2>/dev/null | head -240

echo
echo "===== 6. TOKEN SERVICE REFERENCES ====="
grep -R -nE 'issue_api_token|revoke_api_token|initialize_api_token_store|ALLOWED_SCOPES' \
  app --include='*.py'
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUDIT LOG SCHEMA AND INITIALIZATION ====="
grep -R -n -A35 -B10 -E \
  'CREATE TABLE.*audit_logs|def .*audit|audit_logs' \
  app/services app --include='*.py' | head -300

echo
echo "===== 2. AUDIT LOG WRITERS ====="
grep -R -n -E \
  'INSERT INTO audit_logs|audit_logs.*INSERT|write_audit|save_audit|append_audit' \
  app --include='*.py'

echo
echo "===== 3. TOKEN TESTS ====="
sed -n '1,240p' tests/test_api_tokens.py

echo
echo "===== 4. TOKEN-RELATED AUDIT TESTS ====="
grep -R -n -i -E \
  'token.*audit|audit.*token|issue_token|revoke_token' \
  tests --include='test_*.py'
```

| Item checked | Result |
|---|---|
| Issuing a token with only the `recovery` scope | possible |
| Separation of `approve` and `recovery` | in place |
| Validity (1–365 days) and revocation | in place |
| Displaying and storing the secret value | not shown on screen; only the hash in the DB |
| **Audit log of issuance and revocation** | **not kept** |

## 1.2 Design

1. Make token issuance and recording in the audit log a single DB transaction
2. Make revocation and recording in the audit log a single transaction too
3. Record issuance as `api_token_issued` and revocation as `api_token_revoked`
4. Keep no secret values or hashes in the audit log
5. If the audit log cannot be written, roll back the issuance or revocation as well
6. Record the operator as the root that ran the CLI, like `uid:0`, so that it is not confused with API token IDs

## 1.3 Implementing It

Three files change: `app/services/api_tokens.py`, `app/cli/api_tokens.py` and `tests/test_api_tokens.py`.

> **Run on: VM 230**

```bash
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
```

The 15 token tests and all 193 tests passed, and we also confirmed that issuance is rolled back when the audit log cannot be written.

## 1.4 Reviewing It

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN SERVICE / CLI DIFF ====="
git diff -- app/services/api_tokens.py app/cli/api_tokens.py tests/test_api_tokens.py

echo
echo "===== 2. TOKEN FUNCTION CALL SITES ====="
grep -R -nE 'issue_token\(|revoke_token\(' app tests \
  --include='*.py' \
  --exclude-dir='__pycache__'

echo
echo "===== 3. CLI ACTOR HANDOFF ====="
grep -nE 'import os|actor =|issue_token\(|revoke_token\(' app/cli/api_tokens.py

echo
echo "===== 4. AUDIT TABLE SCHEMA REFERENCES ====="
grep -R -nE 'CREATE TABLE.*audit_logs|audit_logs \(' app/services \
  --include='*.py' \
  --exclude-dir='__pycache__'
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN ISSUE / REVOKE IMPLEMENTATION ====="
sed -n '1,175p' app/services/api_tokens.py

echo
echo "===== 2. CLI ISSUE / REVOKE FLOW ====="
sed -n '125,195p' app/cli/api_tokens.py

echo
echo "===== 3. AUDIT LOG TABLE DEFINITION ====="
sed -n '55,90p' app/services/analysis_history.py

echo
echo "===== 4. AUDIT WRITER TRANSACTION PATTERN ====="
sed -n '150,190p' app/services/execution_gateway.py
sed -n '250,290p' app/services/analysis_history.py
```

`git diff` could not be used because this directory is not a Git repository. The review found two things to fix.

1. In `issue_token()`, validation of the operator (`actor`) is not called; use the same `_validate_actor()` as `revoke_token()`
2. The token audit INSERT uses the `reason` column, but the basic schema of `audit_logs` has no such column (it was added in Part 77); like the existing audit log writes, use only the five basic columns

## 1.5 Fixing It

> **Run on: VM 230**

```bash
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
```

Although the `reason` column was removed from the test `audit_logs`, the SQL in the existing test `test_issue_writes_audit_without_secret` still read `reason`. It was not the service implementation but the test SQL that was out of date.

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== TEST SOURCE: AUDIT ASSERTION ====="
nl -ba tests/test_api_tokens.py | sed -n '105,165p'

echo
echo "===== ALL REASON REFERENCES IN TOKEN TEST ====="
grep -n -C 2 "reason" tests/test_api_tokens.py
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. PATCH TEST QUERY ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_api_tokens.py")
s = p.read_text()
old = '''                "SELECT actor, action, target_type, target_id, reason "
                "FROM audit_logs"
'''
new = '''                "SELECT actor, action, target_type, target_id "
                "FROM audit_logs"
'''
if s.count(old) != 1:
    raise SystemExit("EXPECTED_QUERY_NOT_FOUND_OR_NOT_UNIQUE")
p.write_text(s.replace(old, new, 1))
print("TEST_QUERY_PATCH=APPLIED")
PY

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m compileall -q app tests
echo "COMPILE_EXIT=$?"

echo
echo "===== 3. TOKEN TESTS ====="
venv/bin/python -m unittest tests.test_api_tokens -v
echo "TOKEN_TEST_EXIT=$?"

echo
echo "===== 4. FULL TEST SUITE ====="
venv/bin/python -m unittest discover -s tests -v
echo "FULL_TEST_EXIT=$?"
```

| Item | Result |
|---|---|
| API token tests | 16 passed |
| All tests | **194 passed** |
| Validating `actor` at issuance, rolling back issuance when the audit log fails, recording the revocation audit | passed |

# Chapter 2: A Final Review of the Token Mechanism

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN SERVICE ====="
sed -n '1,300p' app/services/api_tokens.py

echo
echo "===== 2. TOKEN CLI ====="
sed -n '1,300p' app/cli/api_tokens.py

echo
echo "===== 3. API AUTHORIZATION ====="
sed -n '1,220p' app/core/api_auth.py

echo
echo "===== 4. TOKEN-RELATED ROUTE SCOPE CHECK ====="
grep -RInE 'require_scope|verify_token|issue_token|revoke_token|list_tokens' app \
  --include='*.py' \
  --exclude='api_tokens.py' \
  --exclude='api_auth.py' \
  --exclude='*.pyc'

echo
echo "===== 5. FILE PERMISSIONS ====="
stat -c '%A %a %U:%G %n' \
  app/services/api_tokens.py \
  app/cli/api_tokens.py \
  app/core/api_auth.py

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. CLI TOKEN TEST COVERAGE ====="
grep -RInE 'write_token_file|TOKEN_FILE|TOKEN_ISSUED|KeyboardInterrupt|BaseException|revoke_token|issue_token' \
  tests --include='*.py'

echo
echo "===== 2. CLI EXCEPTION HANDLING ====="
grep -n -A18 -B8 'issue_token\|_write_token_file\|revoke_token' \
  app/cli/api_tokens.py

echo
echo "===== 3. TOKEN CLI TEST FILES ====="
find tests -maxdepth 2 -type f \
  \( -iname '*token*' -o -iname '*cli*' \) -print
```

| Item | Judgment | Details |
|---|---|---|
| Scope separation | good | `read`, `analyze`, `approve` and `recovery` are separated per route |
| Token storage | good | only SHA-256 hashes in the DB |
| Authentication | good | checks revocation, expiry and scope |
| Audit log | good | records issuance and revocation |
| CLI display of secrets | good | the token value is not printed to standard output |
| CLI file protection | good | `O_NOFOLLOW`, `O_EXCL`, `0600`, `fsync` |
| CLI tests | insufficient | there are no tests dedicated to the CLI |

# Chapter 3: CLI Tests

## 3.1 How the Current Tests Are Built

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXISTING TOKEN TESTS ====="
sed -n '1,280p' tests/test_api_tokens.py

echo
echo "===== 2. TEST CONFIGURATION ====="
find . -maxdepth 2 -type f \
  \( -name 'conftest.py' -o -name 'pytest.ini' -o -name 'pyproject.toml' -o -name 'setup.cfg' \) \
  -print

echo
echo "===== 3. CLI MODULE IMPORT CHECK ====="
venv/bin/python - <<'PY'
import app.cli.api_tokens as cli
print("CLI_IMPORT=OK")
print("DEFAULT_TOKEN_DIR_CONFIGURED=", cli.DEFAULT_TOKEN_DIR.is_absolute())
print("HAS_WRITE_TOKEN_FILE=", callable(cli._write_token_file))
print("HAS_REQUIRE_ROOT=", callable(cli._require_root))
PY
```

There were 16 token lifecycle tests, and for the CLI only the help text was checked. We leave the existing `tests/test_api_tokens.py` unchanged and add a new `tests/test_api_token_cli.py`. It uses stand-ins and neither issues real tokens nor connects to the production DB.

## 3.2 Adding Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

cat > tests/test_api_token_cli.py <<'PY'
import contextlib
import io
import os
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from app.cli import api_tokens as cli


ROOT_ONLY = unittest.skipUnless(
    os.geteuid() == 0,
    "Filesystem security tests require root",
)


class TestApiTokenCliRootGuard(unittest.TestCase):
    def test_non_root_is_rejected(self):
        with patch.object(cli.os, "geteuid", return_value=1000):
            with self.assertRaises(PermissionError):
                cli._require_root()


@ROOT_ONLY
class TestApiTokenCliFileSecurity(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-cli-token-",
            dir="/root",
        )
        self.root = Path(self.temp_dir.name)
        os.chmod(self.root, 0o700)

    def tearDown(self):
        self.temp_dir.cleanup()

    def test_token_file_is_created_with_root_only_permissions(self):
        output = self.root / "token.txt"

        cli._write_token_file("test-token-secret", output)

        info = output.stat()
        self.assertEqual(info.st_uid, 0)
        self.assertEqual(info.st_mode & 0o777, 0o600)
        self.assertEqual(output.read_text(encoding="ascii"), "test-token-secret\n")

    def test_existing_file_is_never_overwritten(self):
        output = self.root / "existing.txt"
        output.write_text("original-content", encoding="ascii")
        os.chmod(output, 0o600)

        with self.assertRaises(FileExistsError):
            cli._write_token_file("replacement-secret", output)

        self.assertEqual(
            output.read_text(encoding="ascii"),
            "original-content",
        )

    def test_symlink_output_is_rejected_without_modifying_target(self):
        target = self.root / "target.txt"
        link = self.root / "token-link.txt"
        target.write_text("target-content", encoding="ascii")
        os.chmod(target, 0o600)
        link.symlink_to(target)

        with self.assertRaises(FileExistsError):
            cli._write_token_file("replacement-secret", link)

        self.assertEqual(
            target.read_text(encoding="ascii"),
            "target-content",
        )
        self.assertTrue(link.is_symlink())

    def test_symlink_directory_component_is_rejected(self):
        real_dir = self.root / "real"
        real_dir.mkdir(mode=0o700)
        link_dir = self.root / "linked"
        link_dir.symlink_to(real_dir, target_is_directory=True)

        output = link_dir / "token.txt"

        with self.assertRaises(OSError):
            cli._write_token_file("test-secret", output)

        self.assertFalse((real_dir / "token.txt").exists())

    def test_parent_directory_with_group_or_other_access_is_rejected(self):
        unsafe_dir = self.root / "unsafe"
        unsafe_dir.mkdir(mode=0o700)
        os.chmod(unsafe_dir, 0o755)

        with self.assertRaises(PermissionError):
            cli._write_token_file(
                "test-secret",
                unsafe_dir / "token.txt",
            )

        self.assertFalse((unsafe_dir / "token.txt").exists())


class TestApiTokenCliIssueFailureHandling(unittest.TestCase):
    def test_write_failure_triggers_token_revocation(self):
        output = io.StringIO()

        with (
            patch.object(cli, "_require_root"),
            patch.object(cli.os, "geteuid", return_value=0),
            patch.object(cli, "initialize_api_token_store"),
            patch.object(
                cli,
                "issue_token",
                return_value=("a" * 32, "fake-secret"),
            ) as issue,
            patch.object(cli, "_write_token_file", side_effect=OSError("write failed")),
            patch.object(cli, "revoke_token", return_value=True) as revoke,
            patch("sys.argv", [
                "aidm-api-token",
                "issue",
                "--name", "test",
                "--scopes", "read",
                "--output", "/root/test-token-output.txt",
            ]),
            contextlib.redirect_stdout(output),
            contextlib.redirect_stderr(io.StringIO()),
        ):
            result = cli.main()

        self.assertEqual(result, 1)
        issue.assert_called_once()
        revoke.assert_called_once_with("a" * 32, actor="uid:0")
        self.assertNotIn("fake-secret", output.getvalue())

    def test_success_output_never_contains_plaintext_token(self):
        output = io.StringIO()
        fake_secret = "fake-secret-that-must-not-be-printed"

        with (
            patch.object(cli, "_require_root"),
            patch.object(cli.os, "geteuid", return_value=0),
            patch.object(cli, "initialize_api_token_store"),
            patch.object(
                cli,
                "issue_token",
                return_value=("b" * 32, fake_secret),
            ),
            patch.object(cli, "_write_token_file"),
            patch("sys.argv", [
                "aidm-api-token",
                "issue",
                "--name", "test",
                "--scopes", "read",
                "--output", "/root/test-token-output.txt",
            ]),
            contextlib.redirect_stdout(output),
            contextlib.redirect_stderr(io.StringIO()),
        ):
            result = cli.main()

        self.assertEqual(result, 0)
        self.assertIn("TOKEN_ISSUED=YES", output.getvalue())
        self.assertIn("TOKEN_VALUE=NOT_DISPLAYED", output.getvalue())
        self.assertNotIn(fake_secret, output.getvalue())


if __name__ == "__main__":
    unittest.main()
PY

echo "===== 1. COMPILE CHECK ====="
venv/bin/python -m py_compile tests/test_api_token_cli.py
echo "COMPILE_EXIT=$?"

echo
echo "===== 2. CLI SECURITY TESTS ====="
venv/bin/python -m unittest -v tests.test_api_token_cli
echo "CLI_TEST_EXIT=$?"
```

All 8 added tests passed.

- Reject running as anyone other than root
- Reject overwriting an existing file
- Reject symbolic links (to files and directories)
- Reject inappropriate directory permissions
- Create the file owned by root with `0600`
- When writing fails, revoke the issued token
- Do not print secrets to standard output

## 3.3 All Tests

> **Run on: VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPILE CHECK ====="
venv/bin/python -m compileall -q app tests
echo "COMPILE_EXIT=$?"

echo
echo "===== 2. FULL TEST SUITE ====="
venv/bin/python -m unittest discover -s tests -v
TEST_EXIT=$?
echo "FULL_TEST_EXIT=$TEST_EXIT"

echo
echo "===== 3. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

exit "$TEST_EXIT"
```

All 202 passed, and the service remains `active` with `NRestarts=0`.

# Closing Notes

In Part 82 we strengthened token management.

| Item | Result |
|---|---|
| Auditing issuance and revocation | `api_token_issued` and `api_token_revoked` are recorded in the same transaction; rolled back on failure |
| Operator | the CLI records `uid:0` and the like |
| CLI tests | 8 passed |
| Tests | all 202 passed |

In the next part, Part 83, we run the timeout detection built in Part 80 on a schedule with a systemd timer.
