# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 77 — Chapter 4: Keeping Approval Reasons in the Audit Log
# Section: 4.3 Implementing It
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
from pathlib import Path

# 1. analysis_history.py: add an idempotent, additive migration.
p = Path("app/services/analysis_history.py")
s = p.read_text(encoding="utf-8")
old = '''        conn.execute("PRAGMA journal_mode = WAL")
        conn.executescript(SCHEMA)
'''
new = '''        conn.execute("PRAGMA journal_mode = WAL")
        conn.executescript(SCHEMA)

        audit_columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
        }
        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
'''
if s.count(old) != 1:
    raise SystemExit("analysis_history migration target not unique")
p.write_text(s.replace(old, new), encoding="utf-8")

# 2. action_approval.py: validate, sanitize, and persist optional reason.
p = Path("app/services/action_approval.py")
s = p.read_text(encoding="utf-8")
s = s.replace(
    "from app.services.analysis_history import _connection\n",
    "from app.services.analysis_history import _connection\n"
    "from app.services.event_sanitizer import sanitize_analysis_text\n",
)
s = s.replace(
    "def decide_action(proposal_id: str, decision: str, actor: str) -> dict:\n",
    "def decide_action(\n"
    "    proposal_id: str,\n"
    "    decision: str,\n"
    "    actor: str,\n"
    "    reason: str | None = None,\n"
    ") -> dict:\n",
)
old = '''    if not isinstance(actor, str) or not actor or len(actor) > 128:
        raise ValueError("Invalid actor")

    now = datetime.now(timezone.utc).isoformat()
'''
new = '''    if not isinstance(actor, str) or not actor or len(actor) > 128:
        raise ValueError("Invalid actor")
    if reason is not None:
        if (
            not isinstance(reason, str)
            or not reason.strip()
            or len(reason) > 1000
        ):
            raise ValueError("Invalid decision reason")
        safe_reason = sanitize_analysis_text(reason, 1000)
    else:
        safe_reason = None

    now = datetime.now(timezone.utc).isoformat()
'''
if s.count(old) != 1:
    raise SystemExit("action_approval validation target not unique")
s = s.replace(old, new)
old = '''            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id)
               VALUES (?, ?, ?, 'action_proposal', ?)""",
            (now, actor, f"action_{decision}", proposal_id),
'''
new = '''            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id, reason)
               VALUES (?, ?, ?, 'action_proposal', ?, ?)""",
            (now, actor, f"action_{decision}", proposal_id, safe_reason),
'''
if s.count(old) != 1:
    raise SystemExit("action_approval insert target not unique")
p.write_text(s.replace(old, new), encoding="utf-8")

# 3. approvals.py: optional request body with bounded reason.
p = Path("app/api/approvals.py")
s = p.read_text(encoding="utf-8")
s = s.replace(
    "from pydantic import BaseModel\n",
    "from pydantic import BaseModel, Field, field_validator\n",
)
old = '''class ApprovalDecisionResponse(BaseModel):
    proposal_id: UUID
    decision: str
    decided_by: str
    decided_at: str
'''
new = '''class ApprovalDecisionRequest(BaseModel):
    reason: str | None = Field(default=None, min_length=1, max_length=1000)

    @field_validator("reason")
    @classmethod
    def validate_reason(cls, value):
        if value is not None and not value.strip():
            raise ValueError("Reason must not be blank")
        return value


class ApprovalDecisionResponse(BaseModel):
    proposal_id: UUID
    decision: str
    decided_by: str
    decided_at: str
'''
if s.count(old) != 1:
    raise SystemExit("approvals request schema target not unique")
s = s.replace(old, new)
old = '''async def _decide(
    proposal_id: UUID,
    decision: str,
    authorization: str | None,
) -> ApprovalDecisionResponse:
'''
new = '''async def _decide(
    proposal_id: UUID,
    decision: str,
    authorization: str | None,
    request: ApprovalDecisionRequest | None = None,
) -> ApprovalDecisionResponse:
'''
if s.count(old) != 1:
    raise SystemExit("approvals _decide signature target not unique")
s = s.replace(old, new)
s = s.replace(
    'result = decide_action(str(proposal_id), decision, actor)',
    'result = decide_action(\\n'
    '            str(proposal_id), decision, actor,\\n'
    '            request.reason if request is not None else None,\\n'
    '        )',
)
old = '''async def approve_action(
    proposal_id: UUID,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "approved", authorization)
'''
new = '''async def approve_action(
    proposal_id: UUID,
    request: ApprovalDecisionRequest | None = None,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "approved", authorization, request)
'''
if s.count(old) != 1:
    raise SystemExit("approve endpoint target not unique")
s = s.replace(old, new)
old = '''async def reject_action(
    proposal_id: UUID,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "rejected", authorization)
'''
new = '''async def reject_action(
    proposal_id: UUID,
    request: ApprovalDecisionRequest | None = None,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "rejected", authorization, request)
'''
if s.count(old) != 1:
    raise SystemExit("reject endpoint target not unique")
p.write_text(s.replace(old, new), encoding="utf-8")

# 4. tests/test_action_approval.py: schema, behavior, API, migration coverage.
p = Path("tests/test_action_approval.py")
s = p.read_text(encoding="utf-8")
s = s.replace(
    "import sqlite3\nimport unittest\n",
    "import sqlite3\nimport tempfile\nimport unittest\nfrom pathlib import Path\n",
)
s = s.replace(
    "                target_id TEXT NOT NULL\n",
    "                target_id TEXT NOT NULL,\n"
    "                reason TEXT\n",
    1,
)
s = s.replace(
    "    def decide(self, decision, actor=\"a\" * 32):\n",
    "    def decide(self, decision, actor=\"a\" * 32, reason=None):\n",
)
s = s.replace(
    "            return decide_action(self.proposal_id, decision, actor)\n",
    "            return decide_action(self.proposal_id, decision, actor, reason)\n",
    1,
)
insert_after = '''    def test_reject_records_rejection(self):
'''
addition = '''    def test_reason_is_sanitized_and_saved_to_audit(self):
        self.decide(
            "approved",
            reason="Reviewed; password=top-secret; contact user@example.com; IP 8.8.8.8",
        )
        audit = self.conn.execute(
            "SELECT reason FROM audit_logs"
        ).fetchone()
        self.assertIn("[REDACTED_SECRET]", audit["reason"])
        self.assertIn("[REDACTED_EMAIL]", audit["reason"])
        self.assertIn("[REDACTED_IP]", audit["reason"])
        self.assertNotIn("top-secret", audit["reason"])
        self.assertNotIn("user@example.com", audit["reason"])
        self.assertNotIn("8.8.8.8", audit["reason"])

    def test_reason_is_optional_for_legacy_callers(self):
        self.decide("approved")
        audit = self.conn.execute(
            "SELECT reason FROM audit_logs"
        ).fetchone()
        self.assertIsNone(audit["reason"])

    def test_invalid_reason_is_rejected(self):
        for reason in ("", "   ", "x" * 1001, 123):
            with self.subTest(reason_type=type(reason).__name__):
                with self.assertRaises(ValueError):
                    self.decide("approved", reason=reason)

'''
if s.count(insert_after) != 1:
    raise SystemExit("approval test insertion point not unique")
s = s.replace(insert_after, addition + insert_after)

# HTTP test helper accepts an optional JSON reason.
old = '''    def post(self, operation="approve", authorization=None, include_auth=True):
        headers = {}
        if include_auth:
            headers["Authorization"] = authorization or self.authorization
        return self.client.post(
            f"/api/v1/approvals/{self.proposal_id}/{operation}",
            headers=headers,
        )
'''
new = '''    def post(
        self, operation="approve", authorization=None,
        include_auth=True, reason=None,
    ):
        headers = {}
        if include_auth:
            headers["Authorization"] = authorization or self.authorization
        kwargs = {"headers": headers}
        if reason is not None:
            kwargs["json"] = {"reason": reason}
        return self.client.post(
            f"/api/v1/approvals/{self.proposal_id}/{operation}",
            **kwargs,
        )
'''
if s.count(old) != 1:
    raise SystemExit("HTTP post helper target not unique")
s = s.replace(old, new)

# Existing HTTP success mock now expects the optional fourth argument.
s = s.replace(
    '''        self.assertEqual(response.json()["decided_by"], self.token_id)
        decide.assert_called_once_with(
            self.proposal_id, "approved", self.token_id
        )
''',
    '''        self.assertEqual(response.json()["decided_by"], self.token_id)
        decide.assert_called_once_with(
            self.proposal_id, "approved", self.token_id, None
        )
''',
    1,
)

# Add request validation and forwarding tests.
needle = '''    def test_reject_http_success(self):
'''
extra = '''    def test_approval_reason_is_forwarded(self):
        result = {
            "proposal_id": self.proposal_id,
            "decision": "approved",
            "decided_by": self.token_id,
            "decided_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch("app.api.approvals.decide_action", return_value=result) as decide,
        ):
            response = self.post(reason="Reviewed by operator")

        self.assertEqual(response.status_code, 200)
        decide.assert_called_once_with(
            self.proposal_id, "approved", self.token_id,
            "Reviewed by operator",
        )

    def test_blank_approval_reason_is_rejected(self):
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(reason="   ")
        self.assertEqual(response.status_code, 422)

    def test_overlong_approval_reason_is_rejected(self):
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(reason="x" * 1001)
        self.assertEqual(response.status_code, 422)

'''
if s.count(needle) != 1:
    raise SystemExit("HTTP test insertion point not unique")
s = s.replace(needle, extra + needle)

# Add migration test using a temporary legacy database only.
s += '''

class TestAuditReasonMigration(unittest.TestCase):
    def test_legacy_audit_table_gets_nullable_reason_column_idempotently(self):
        from app.services import analysis_history

        with tempfile.TemporaryDirectory(prefix="audit-migration-test-") as temp:
            db_path = Path(temp) / "legacy.db"
            conn = sqlite3.connect(db_path)
            conn.execute("""
                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL
                )
            """)
            conn.execute("""
                INSERT INTO audit_logs
                (occurred_at, actor, action, target_type, target_id)
                VALUES ('2026-01-01T00:00:00+00:00', 'old-actor',
                        'old-action', 'action_proposal', 'old-id')
            """)
            conn.commit()
            conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                analysis_history.initialize_database()
                analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            columns = {
                row[1] for row in conn.execute("PRAGMA table_info(audit_logs)")
            }
            old_row = conn.execute(
                "SELECT actor, action, target_id, reason FROM audit_logs"
            ).fetchone()
            conn.close()

            self.assertIn("reason", columns)
            self.assertEqual(
                old_row,
                ("old-actor", "old-action", "old-id", None),
            )
'''

p.write_text(s, encoding="utf-8")
print("FOUR_APPROVED_FILES_UPDATED=YES")
PY

echo
echo "===== TARGETED APPROVAL TESTS ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    tests.test_action_approval -v
TARGETED_EXIT=$?
echo "TARGETED_EXIT=$TARGETED_EXIT"

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    discover -s tests -p 'test_*.py' -v
FULL_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_EXIT"

echo
echo "===== APPROVED FILES ONLY ====="
stat -c '%n | %U:%G | %a | %s bytes' \
    app/services/analysis_history.py \
    app/services/action_approval.py \
    app/api/approvals.py \
    tests/test_action_approval.py
sha256sum \
    app/services/analysis_history.py \
    app/services/action_approval.py \
    app/api/approvals.py \
    tests/test_action_approval.py

echo
echo "===== SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts

echo
echo "TARGETED_EXIT=$TARGETED_EXIT"
echo "FULL_TEST_EXIT=$FULL_EXIT"
