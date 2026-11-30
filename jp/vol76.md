---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第76部　操作の提案を承認・拒否する仕組み"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第76部です。第75部までで、AI の分析と防御の判断が、承認待ち（`PENDING`）の操作の提案を作るところまでできました。ここでは、その提案を人が承認・拒否する仕組みを作ります。

| 決めたこと | 内容 |
|---|---|
| 状態の移り変わり | `PENDING` から `APPROVED`（承認）か `REJECTED`（拒否）へ、1回だけ。終わった状態からの承認・拒否のやり直しはできない |
| 同時の要求 | SQLite のトランザクションと条件付きの UPDATE で、1回しか状態が変わらないようにする。2回目は `409 Conflict` |
| 記録 | 承認した人（API トークンの ID）・日時・操作を監査ログに残す |
| 権限 | 承認・拒否には新しい `approve` の権限を使う。分析用の `analyze` の権限では承認できない |
| 防御の操作 | 承認しても、IP の遮断などは実行しない（実行は別の工程） |

既存の DB のテーブル（`action_proposals`・`action_approvals`・`audit_logs`）を使い、テーブルは作りません。本番のサービスは再起動しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　今の作りを調べる

## 1.1　操作の提案と承認

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. ACTION AND APPROVAL IMPLEMENTATION ====="
grep -R -n -E \
'class .*Action|ApprovalStatus|approval_status|APPROVED|REJECTED|PENDING|approve|reject|execute_action|execute.*block' \
app --include='*.py' | head -260

echo
echo "===== 2. API ROUTERS ====="
find app/api -maxdepth 2 -type f -name '*.py' -print

echo
echo "===== 3. ACTION AND HISTORY RELATED FILES ====="
find app -type f -name '*.py' \
  | grep -E 'action|approval|history|audit|policy'

echo
echo "===== 4. ROUTE REGISTRATION ====="
grep -n -E 'include_router|action_router|approval_router' app/main.py

echo
echo "===== 5. TEST COVERAGE ====="
grep -R -n -E \
'approval_status|approve|reject|ActionProposal|execute_action|idempot|duplicate' \
tests --include='test_*.py' | head -240

echo
echo "READ_ONLY_APPROVAL_WORKFLOW_INSPECTION=COMPLETE"
```

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. ANALYSIS HISTORY IMPLEMENTATION ====="
sed -n '1,360p' app/services/analysis_history.py

echo
echo "===== 2. ANALYSIS HISTORY TESTS ====="
sed -n '1,280p' tests/test_analysis_history_policy.py

echo
echo "===== 3. ACTION AND APPROVAL SCHEMA ====="
sed -n '1,180p' app/schemas/action.py

echo
echo "===== 4. DATABASE TABLE DEFINITIONS (SOURCE ONLY) ====="
grep -R -n -E \
'CREATE TABLE|CREATE INDEX|analysis_history|action_proposals|approvals|approval' \
app --include='*.py' | head -220

echo
echo "READ_ONLY_HISTORY_INSPECTION=COMPLETE"
```

| 機能 | 今の状態 |
|---|---|
| 承認待ちの保存 | 実装済み |
| 承認・拒否の API | 無い |
| 承認した人・日時 | DB に列は有る |
| 二重の承認の拒否・承認のあとの二重の実行の防止 | 無い |
| 監査ログ | 分析を作ったときだけ |

## 1.2　認証の作り

> **実行先：VM 230**

```bash
ROOT=/opt/ai-defense-manager
cd "$ROOT" || exit 1

echo "===== 1. EXISTING API AUTHENTICATION PATTERN ====="
sed -n '1,240p' app/api/analysis.py
echo
sed -n '1,260p' app/api/wazuh.py

echo
echo "===== 2. AUTHENTICATION DEPENDENCY ====="
sed -n '1,280p' app/core/api_auth.py

echo
echo "===== 3. API TOKEN SCOPE DEFINITIONS ====="
sed -n '1,260p' app/services/api_tokens.py

echo
echo "===== 4. ROUTER REGISTRATION CONTEXT ====="
sed -n '70,140p' app/main.py

echo
echo "===== 5. APPROVAL-RELATED CONFIGURATION ====="
grep -R -n -E 'require_scope\\(|read|analyze|admin|approve|approval' \
    app/core app/api app/services --include='*.py' | head -220

echo
echo "READ_ONLY_AUTH_INSPECTION=COMPLETE"
```

API トークンの権限は `read` と `analyze` の2つだけでした。承認に `analyze` を使い回すと、分析用のトークンにも防御の操作を承認する権限を与えてしまいます。そこで、承認には独立した `approve` の権限を設けます。変えるのは次の5つのファイルです。

| ファイル | 変更 |
|---|---|
| `app/services/action_approval.py`（新規） | 承認・拒否、排他制御、監査ログ |
| `app/api/approvals.py`（新規） | 承認・拒否の API |
| `tests/test_action_approval.py`（新規） | 状態の移り変わり・競合・二重の操作のテスト |
| `app/services/api_tokens.py` | `approve` の権限を足す |
| `app/main.py` | 承認の API のルーターを登録する |

# 第2章　承認・拒否を作る

## 2.1　承認のサービスと API を作る

> **実行先：VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

# 1. Transactional approval service
cat > app/services/action_approval.py <<'PY'
from datetime import datetime, timezone

from app.services.analysis_history import _connection


class ProposalNotFoundError(LookupError):
    pass


class DecisionConflictError(ValueError):
    pass


class ApprovalIntegrityError(RuntimeError):
    pass


def decide_action(proposal_id: str, decision: str, actor: str) -> dict:
    if decision not in {"approved", "rejected"}:
        raise ValueError("Invalid approval decision")
    if not isinstance(actor, str) or not actor or len(actor) > 128:
        raise ValueError("Invalid actor")

    now = datetime.now(timezone.utc).isoformat()

    with _connection() as conn:
        conn.execute("BEGIN IMMEDIATE")

        proposal = conn.execute(
            "SELECT status FROM action_proposals WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        if proposal is None:
            raise ProposalNotFoundError()

        if proposal["status"] != "pending":
            raise DecisionConflictError()

        approval = conn.execute(
            "SELECT decision FROM action_approvals WHERE proposal_id = ?",
            (proposal_id,),
        ).fetchone()

        if approval is None or approval["decision"] != "pending":
            raise ApprovalIntegrityError()

        updated = conn.execute(
            """UPDATE action_proposals SET status = ?
               WHERE proposal_id = ? AND status = 'pending'""",
            (decision, proposal_id),
        )
        if updated.rowcount != 1:
            raise DecisionConflictError()

        updated = conn.execute(
            """UPDATE action_approvals
               SET decision = ?, decided_by = ?, decided_at = ?
               WHERE proposal_id = ? AND decision = 'pending'""",
            (decision, actor, now, proposal_id),
        )
        if updated.rowcount != 1:
            raise ApprovalIntegrityError()

        conn.execute(
            """INSERT INTO audit_logs
               (occurred_at, actor, action, target_type, target_id)
               VALUES (?, ?, ?, 'action_proposal', ?)""",
            (now, actor, f"action_{decision}", proposal_id),
        )

    return {
        "proposal_id": proposal_id,
        "decision": decision,
        "decided_by": actor,
        "decided_at": now,
    }
PY

# 2. Approval API
cat > app/api/approvals.py <<'PY'
import sqlite3
from uuid import UUID

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import BaseModel

from app.core.api_auth import require_scope
from app.services.action_approval import (
    ApprovalIntegrityError,
    DecisionConflictError,
    ProposalNotFoundError,
    decide_action,
)

router = APIRouter(prefix="/api/v1/approvals", tags=["Action Approvals"])


class ApprovalDecisionResponse(BaseModel):
    proposal_id: UUID
    decision: str
    decided_by: str
    decided_at: str


def _actor(authorization: str | None) -> str:
    if not authorization:
        raise HTTPException(status_code=401, detail="Bearer token required")

    scheme, separator, token = authorization.partition(" ")
    token_id, token_separator, _secret = token.partition(".")

    if (
        not separator
        or scheme.lower() != "bearer"
        or not token_separator
        or len(token_id) != 32
    ):
        raise HTTPException(status_code=401, detail="Invalid bearer authorization")

    return token_id


async def _decide(
    proposal_id: UUID,
    decision: str,
    authorization: str | None,
) -> ApprovalDecisionResponse:
    actor = _actor(authorization)

    try:
        result = decide_action(str(proposal_id), decision, actor)
    except ProposalNotFoundError as exc:
        raise HTTPException(status_code=404, detail="Action proposal not found") from exc
    except DecisionConflictError as exc:
        raise HTTPException(status_code=409, detail="Action proposal has already been decided") from exc
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(status_code=503, detail="Approval service unavailable") from exc
    except ApprovalIntegrityError as exc:
        raise HTTPException(status_code=500, detail="Approval record integrity failure") from exc

    return ApprovalDecisionResponse(**result)


@router.post(
    "/{proposal_id}/approve",
    response_model=ApprovalDecisionResponse,
    dependencies=[Depends(require_scope("approve"))],
)
async def approve_action(
    proposal_id: UUID,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "approved", authorization)


@router.post(
    "/{proposal_id}/reject",
    response_model=ApprovalDecisionResponse,
    dependencies=[Depends(require_scope("approve"))],
)
async def reject_action(
    proposal_id: UUID,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    return await _decide(proposal_id, "rejected", authorization)
PY

# 3. Add dedicated token scope
python - <<'PY'
from pathlib import Path
p = Path("app/services/api_tokens.py")
s = p.read_text()
old = 'ALLOWED_SCOPES = frozenset({"read", "analyze"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve"})'
if old not in s and new not in s:
    raise SystemExit("Unexpected ALLOWED_SCOPES definition; no change made")
p.write_text(s.replace(old, new))
PY

# 4. Register router
python - <<'PY'
from pathlib import Path
p = Path("app/main.py")
s = p.read_text()

if "from app.api.approvals import router as approvals_router" not in s:
    anchor = "from app.api.analysis import router as analysis_router"
    if anchor not in s:
        raise SystemExit("Could not find analysis router import")
    s = s.replace(anchor, anchor + "\nfrom app.api.approvals import router as approvals_router")

if "app.include_router(approvals_router)" not in s:
    anchor = "app.include_router(analysis_router)"
    if anchor not in s:
        raise SystemExit("Could not find analysis router registration")
    s = s.replace(anchor, anchor + "\napp.include_router(approvals_router)")

p.write_text(s)
PY

# 5. In-memory tests; no production database access
cat > tests/test_action_approval.py <<'PY'
import sqlite3
import unittest
from contextlib import contextmanager
from unittest.mock import patch
from uuid import uuid4

from app.services.analysis_history import SCHEMA
from app.services.action_approval import (
    ApprovalIntegrityError,
    DecisionConflictError,
    ProposalNotFoundError,
    decide_action,
)
from app.services.api_tokens import ALLOWED_SCOPES


class TestActionApproval(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript(SCHEMA)

        self.proposal_id = str(uuid4())
        run_id = str(uuid4())

        self.conn.execute(
            """INSERT INTO analysis_runs
               (run_id, request_id, created_at, severity, confidence, summary,
                recommended_action, reasoning, evidence_count, status)
               VALUES (?, ?, ?, 'high', 0.95, 'test', 'notify', 'test', 1, 'completed')""",
            (run_id, str(uuid4()), "2026-11-27T00:00:00+00:00"),
        )
        self.conn.execute(
            """INSERT INTO action_proposals
               (proposal_id, run_id, action_type, requires_human_approval,
                status, created_at)
               VALUES (?, ?, 'notify', 1, 'pending', '2026-11-27T00:00:00+00:00')""",
            (self.proposal_id, run_id),
        )
        self.conn.execute(
            """INSERT INTO action_approvals (approval_id, proposal_id, decision)
               VALUES (?, ?, 'pending')""",
            (str(uuid4()), self.proposal_id),
        )
        self.conn.commit()

        @contextmanager
        def fake_connection():
            with self.conn:
                yield self.conn

        self.fake_connection = fake_connection

    def tearDown(self):
        self.conn.close()

    def call_decide(self, decision, actor="a" * 32):
        with patch(
            "app.services.action_approval._connection",
            self.fake_connection,
        ):
            return decide_action(self.proposal_id, decision, actor)

    def test_approve_updates_proposal_approval_and_audit(self):
        result = self.call_decide("approved")
        proposal = self.conn.execute(
            "SELECT status FROM action_proposals"
        ).fetchone()
        approval = self.conn.execute(
            "SELECT decision, decided_by, decided_at FROM action_approvals"
        ).fetchone()
        audit = self.conn.execute(
            "SELECT actor, action, target_id FROM audit_logs"
        ).fetchone()

        self.assertEqual(proposal["status"], "approved")
        self.assertEqual(approval["decision"], "approved")
        self.assertEqual(approval["decided_by"], "a" * 32)
        self.assertTrue(approval["decided_at"])
        self.assertEqual(audit["action"], "action_approved")
        self.assertEqual(audit["target_id"], self.proposal_id)
        self.assertEqual(result["decision"], "approved")

    def test_reject_records_rejection(self):
        result = self.call_decide("rejected")
        self.assertEqual(result["decision"], "rejected")
        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "rejected",
        )

    def test_second_decision_is_rejected_without_second_audit(self):
        self.call_decide("approved")
        with self.assertRaises(DecisionConflictError):
            self.call_decide("rejected", "b" * 32)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_unknown_proposal_is_rejected(self):
        with patch("app.services.action_approval._connection", self.fake_connection):
            with self.assertRaises(ProposalNotFoundError):
                decide_action(str(uuid4()), "approved", "a" * 32)

    def test_invalid_decision_and_actor_are_rejected(self):
        with self.assertRaises(ValueError):
            self.call_decide("executed")
        with self.assertRaises(ValueError):
            self.call_decide("approved", "")

    def test_inconsistent_approval_rolls_back_proposal_update(self):
        self.conn.execute(
            "UPDATE action_approvals SET decision = 'approved'"
        )
        self.conn.commit()

        with self.assertRaises(ApprovalIntegrityError):
            self.call_decide("approved")

        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "pending",
        )

    def test_approve_scope_exists(self):
        self.assertIn("approve", ALLOWED_SCOPES)


if __name__ == "__main__":
    unittest.main()
PY

echo "===== TARGETED APPROVAL TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_action_approval.py' -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py

echo
echo "===== ROUTER AND SCOPE REGISTRATION ====="
grep -n -E 'approvals_router|ALLOWED_SCOPES' \
  app/main.py app/services/api_tokens.py

echo
echo "===== SERVICE STATUS (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

echo
echo "APPROVAL_IMPLEMENTATION_TESTS_COMPLETE"
```

> **注意：** 構築時、このスクリプトで反映されたのは、承認のサービス（`action_approval.py`）と API（`approvals.py`）の2つのファイルを作るところまででした。Ubuntu では `python` という名前のコマンドが無いので、そのあとの `python - <<'PY'`（権限の追加・ルーターの登録）で止まり、テストのファイルは作られていません。残りは 2.2 で行います。

## 2.2　残りの3つを反映する

root で、`python3` を使い、途中まで反映されていても大丈夫なように（何度実行しても同じ結果になるように）残りの3つのファイルを反映します。テストは、本番の DB を使わず、メモリの上の SQLite に必要な3つのテーブルだけを作ります。

> **実行先：VM 230**

```bash
sudo -i bash <<'ROOT'
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. APPLY APPROVE SCOPE ====="
python3 - <<'PY'
from pathlib import Path
p = Path("app/services/api_tokens.py")
s = p.read_text()
old = 'ALLOWED_SCOPES = frozenset({"read", "analyze"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve"})'
if old in s:
    s = s.replace(old, new, 1)
elif new not in s:
    raise SystemExit("Unexpected ALLOWED_SCOPES; refusing to modify")
p.write_text(s)
print("APPROVE_SCOPE_READY")
PY

echo
echo "===== 2. REGISTER APPROVAL ROUTER ====="
python3 - <<'PY'
from pathlib import Path
p = Path("app/main.py")
s = p.read_text()
imp = "from app.api.approvals import router as approvals_router"
anchor = "from app.api.wazuh import router as wazuh_router"

if imp not in s:
    if anchor not in s:
        raise SystemExit("Wazuh router import not found")
    s = s.replace(anchor, anchor + "\n" + imp, 1)

reg = "app.include_router(approvals_router)"
anchor_reg = "app.include_router(wazuh_router)"
if reg not in s:
    if anchor_reg not in s:
        raise SystemExit("Wazuh router registration not found")
    s = s.replace(anchor_reg, anchor_reg + "\n" + reg, 1)

p.write_text(s)
print("APPROVAL_ROUTER_READY")
PY

echo
echo "===== 3. CREATE APPROVAL TESTS ====="
cat > tests/test_action_approval.py <<'PY'
import sqlite3
import unittest
from contextlib import contextmanager
from unittest.mock import patch
from uuid import uuid4

from app.services.action_approval import (
    ApprovalIntegrityError,
    DecisionConflictError,
    ProposalNotFoundError,
    decide_action,
)
from app.services.api_tokens import ALLOWED_SCOPES


class TestActionApproval(unittest.TestCase):
    def setUp(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY,
                status TEXT NOT NULL
            );
            CREATE TABLE action_approvals (
                approval_id TEXT PRIMARY KEY,
                proposal_id TEXT UNIQUE NOT NULL,
                decision TEXT NOT NULL,
                decided_by TEXT,
                decided_at TEXT
            );
            CREATE TABLE audit_logs (
                audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                occurred_at TEXT NOT NULL,
                actor TEXT NOT NULL,
                action TEXT NOT NULL,
                target_type TEXT NOT NULL,
                target_id TEXT NOT NULL
            );
        """)
        self.proposal_id = str(uuid4())
        self.conn.execute(
            "INSERT INTO action_proposals VALUES (?, 'pending')",
            (self.proposal_id,),
        )
        self.conn.execute(
            """INSERT INTO action_approvals
               (approval_id, proposal_id, decision)
               VALUES (?, ?, 'pending')""",
            (str(uuid4()), self.proposal_id),
        )
        self.conn.commit()

        @contextmanager
        def fake_connection():
            yield self.conn

        self.fake_connection = fake_connection

    def tearDown(self):
        self.conn.close()

    def decide(self, decision, actor="a" * 32):
        with patch(
            "app.services.action_approval._connection",
            self.fake_connection,
        ):
            return decide_action(self.proposal_id, decision, actor)

    def test_approve_updates_records_and_audit(self):
        result = self.decide("approved")
        proposal = self.conn.execute(
            "SELECT status FROM action_proposals"
        ).fetchone()
        approval = self.conn.execute(
            "SELECT decision, decided_by, decided_at FROM action_approvals"
        ).fetchone()
        audit = self.conn.execute(
            "SELECT actor, action, target_id FROM audit_logs"
        ).fetchone()
        self.assertEqual(proposal["status"], "approved")
        self.assertEqual(approval["decision"], "approved")
        self.assertEqual(approval["decided_by"], "a" * 32)
        self.assertTrue(approval["decided_at"])
        self.assertEqual(audit["action"], "action_approved")
        self.assertEqual(audit["target_id"], self.proposal_id)
        self.assertEqual(result["decision"], "approved")

    def test_reject_records_rejection(self):
        result = self.decide("rejected")
        self.assertEqual(result["decision"], "rejected")
        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "rejected",
        )
        self.assertEqual(
            self.conn.execute("SELECT decision FROM action_approvals").fetchone()[0],
            "rejected",
        )
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_second_decision_conflicts(self):
        self.decide("approved")
        with self.assertRaises(DecisionConflictError):
            self.decide("rejected", "b" * 32)
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            1,
        )

    def test_unknown_proposal(self):
        with patch(
            "app.services.action_approval._connection",
            self.fake_connection,
        ):
            with self.assertRaises(ProposalNotFoundError):
                decide_action(str(uuid4()), "approved", "a" * 32)

    def test_invalid_decision_and_actor(self):
        with self.assertRaises(ValueError):
            self.decide("executed")
        with self.assertRaises(ValueError):
            self.decide("approved", "")

    def test_integrity_error_rolls_back(self):
        self.conn.execute(
            "UPDATE action_approvals SET decision='approved'"
        )
        self.conn.commit()
        with self.assertRaises(ApprovalIntegrityError):
            self.decide("approved")
        self.assertEqual(
            self.conn.execute("SELECT status FROM action_proposals").fetchone()[0],
            "pending",
        )
        self.assertEqual(
            self.conn.execute("SELECT COUNT(*) FROM audit_logs").fetchone()[0],
            0,
        )

    def test_approve_scope_is_registered(self):
        self.assertEqual(
            ALLOWED_SCOPES,
            frozenset({"read", "analyze", "approve"}),
        )


if __name__ == "__main__":
    unittest.main()
PY
chown root:root tests/test_action_approval.py
chmod 0644 tests/test_action_approval.py

echo
echo "===== 4. TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 6. FILE METADATA AND HASHES ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py
sha256sum \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py

echo
echo "===== 7. ROUTER AND SCOPE ====="
grep -n 'ALLOWED_SCOPES' app/services/api_tokens.py
grep -n -E 'approvals_router|include_router' app/main.py

echo
echo "===== 8. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

echo
echo "APPROVAL_IMPLEMENTATION_VERIFICATION_COMPLETE"
ROOT
```

承認・拒否・監査ログなどのテストは合格しましたが、1件が失敗しました。テスト用の SQLite の接続で、1回目の承認のあとにトランザクションが終わっていなかったため、2回目で `cannot start a transaction within a transaction` になったものです。承認のサービスの二重の承認の防止の作りではなく、テストの側の問題でした。

## 2.3　テストを直す

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== FIX TEST CONNECTION TRANSACTION HANDLING ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_action_approval.py")
s = p.read_text()

old = """        @contextmanager
        def fake_connection():
            yield self.conn
"""
new = """        @contextmanager
        def fake_connection():
            with self.conn:
                yield self.conn
"""

if old not in s:
    raise SystemExit("Expected test connection block not found; no change made")

p.write_text(s.replace(old, new, 1))
print("TEST_CONNECTION_FIX_APPLIED")
PY

echo
echo "===== TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== APPROVAL IMPLEMENTATION FILES ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/action_approval.py \
  app/api/approvals.py \
  tests/test_action_approval.py \
  app/services/api_tokens.py \
  app/main.py

echo
echo "===== ROUTER AND SCOPE ====="
grep -n 'ALLOWED_SCOPES' app/services/api_tokens.py
grep -n -E 'approvals_router|include_router' app/main.py

echo
echo "===== SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
```

| 項目 | 結果 |
|---|---|
| 承認の機能のテスト | 7件 合格 |
| 全テスト | **82件 合格** |
| 承認・拒否の排他制御、承認した人・日時、監査ログ、異常時のロールバック | 合格 |
| `ai-defense-manager.service` | `active (running)`、再起動していない |

# 第3章　HTTP を通した承認のテスト

## 3.1　テストを足す

ルートの登録、Bearer の認証、`approve` の権限の判定、対象が無いときの `404`、二重の決定の `409` を、`TestClient` と模したもので確かめます。本番の DB や実際の承認の記録は使いません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUTH DEPENDENCY IMPLEMENTATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 2. EXISTING HTTP TEST PATTERN ====="
grep -n -A100 -B15 'class TestSecurityAnalysisHTTP' \
  tests/test_security_analysis_api.py

echo
echo "===== 3. APPROVAL ROUTER IMPLEMENTATION ====="
sed -n '1,240p' app/api/approvals.py

echo
echo "===== 4. MAIN APP ROUTER REGISTRATION ====="
grep -n -E 'approvals_router|include_router|FastAPI\\(' app/main.py

echo
echo "===== 5. APPROVAL SERVICE ERROR MAPPING ====="
sed -n '1,220p' app/services/action_approval.py

echo
echo "APPROVAL_HTTP_TEST_DESIGN_INSPECTION_COMPLETE"
```

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. ADD APPROVAL HTTP TESTS ====="
cat >> tests/test_action_approval.py <<'PY'


class TestApprovalHTTP(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from fastapi.testclient import TestClient
        from app.main import app
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.proposal_id = str(uuid4())
        self.token_id = "a" * 32
        self.authorization = f"Bearer {self.token_id}.test-secret"

    def post(self, operation="approve", authorization=None):
        headers = {}
        if authorization is not None:
            headers["Authorization"] = authorization
        return self.client.post(
            f"/api/v1/approvals/{self.proposal_id}/{operation}",
            headers=headers,
        )

    def test_approval_route_requires_authentication(self):
        response = self.post()
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_approval_route_rejects_invalid_token(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.post(authorization=self.authorization)
        self.assertEqual(response.status_code, 401)

    def test_approval_route_requires_approve_scope(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ):
            response = self.post(authorization=self.authorization)
        self.assertEqual(response.status_code, 403)

    def test_approval_route_rejects_malformed_actor_token(self):
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(
                authorization="Bearer malformed-token"
            )
        self.assertEqual(response.status_code, 401)

    def test_approve_http_success(self):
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
            response = self.post()

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "approved")
        self.assertEqual(response.json()["decided_by"], self.token_id)
        decide.assert_called_once_with(
            self.proposal_id, "approved", self.token_id
        )

    def test_reject_http_success(self):
        result = {
            "proposal_id": self.proposal_id,
            "decision": "rejected",
            "decided_by": self.token_id,
            "decided_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch("app.api.approvals.decide_action", return_value=result),
        ):
            response = self.post("reject")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["decision"], "rejected")

    def test_unknown_proposal_maps_to_404(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=ProposalNotFoundError(),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 404)

    def test_already_decided_proposal_maps_to_409(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=DecisionConflictError(),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 409)

    def test_database_error_maps_to_503(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=sqlite3.OperationalError("test database failure"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 503)

    def test_integrity_error_maps_to_500(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.approvals.decide_action",
                side_effect=ApprovalIntegrityError(),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 500)
PY

echo
echo "===== 2. TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v

echo
echo "===== 4. APPROVAL TEST FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' tests/test_action_approval.py
sha256sum tests/test_action_approval.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

echo
echo "APPROVAL_HTTP_TESTS_COMPLETE"
```

認証なし・無効なトークン・権限の不足の4件は合格しましたが、正常な場合と `404`・`409`・`500`・`503` の場合がすべて `401` になりました。

## 3.2　テストを直す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. FIX HTTP TEST AUTH HEADER DEFAULT ====="
python3 - <<'PY'
from pathlib import Path

path = Path("tests/test_action_approval.py")
source = path.read_text()

old = '''    def post(self, operation="approve", authorization=None):
        headers = {}
        if authorization is not None:
            headers["Authorization"] = authorization
        return self.client.post(
'''

new = '''    def post(self, operation="approve", authorization=None, include_auth=True):
        headers = {}
        if include_auth:
            headers["Authorization"] = authorization or self.authorization
        return self.client.post(
'''

if source.count(old) != 1:
    raise SystemExit("Expected post() helper not found exactly once")

source = source.replace(old, new)

old_no_auth = '''    def test_approval_route_requires_authentication(self):
        response = self.post()
'''
new_no_auth = '''    def test_approval_route_requires_authentication(self):
        response = self.post(include_auth=False)
'''

if source.count(old_no_auth) != 1:
    raise SystemExit("Expected unauthenticated test not found exactly once")

source = source.replace(old_no_auth, new_no_auth)
path.write_text(source)
print("HTTP_TEST_AUTH_HEADER_FIX_APPLIED")
PY

echo
echo "===== 2. TARGETED APPROVAL TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_action_approval.py' -v
TARGETED_EXIT=$?
echo "TARGETED_TEST_EXIT=$TARGETED_EXIT"

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v
FULL_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_EXIT"

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' tests/test_action_approval.py
sha256sum tests/test_action_approval.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts

test "$TARGETED_EXIT" -eq 0 && test "$FULL_EXIT" -eq 0
```

| 確認した項目 | 結果 |
|---|---|
| 承認のサービスのテスト | 7件 合格 |
| HTTP の認証・権限のテスト | 4件 合格 |
| HTTP の承認・拒否・例外の処理 | 6件 合格 |
| **全テスト** | **92件 合格** |

> **注意：** 監査ログの承認した人（`decided_by`）は、人の名前ではなく API トークンの ID です。トークンを担当者ごとに分けて使えば、誰の資格で承認したかを追えます。

# 第4章　承認専用のトークンを発行する

## 4.1　発行の仕組みを確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN ISSUE FUNCTION REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'issue_token|list_tokens|revoke_token|initialize_api_token_store' \
  app tests scripts 2>/dev/null || true

echo
echo "===== 2. TOKEN MANAGEMENT FILES ====="
find app scripts -maxdepth 3 -type f \
  \( -iname '*token*' -o -iname '*auth*' \) \
  -printf '%p | %u:%g | %m | %s bytes\n' 2>/dev/null

echo
echo "===== 3. TOKEN SERVICE PUBLIC FUNCTIONS ====="
grep -n '^def ' app/services/api_tokens.py

echo
echo "===== 4. SERVICE START CONFIGURATION (NO ENV VALUES) ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ExecStart -p WorkingDirectory \
  -p ActiveState -p SubState -p NRestarts

echo
echo "===== 5. TOKEN ISSUE DOCUMENTATION REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -i -E 'API token|token issuance|issue.*token|approve.*scope' \
  README* docs 2>/dev/null | head -80 || true

echo
echo "TOKEN_ISSUANCE_DISCOVERY_COMPLETE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN CLI IMPLEMENTATION ====="
sed -n '1,240p' app/cli/api_tokens.py

echo
echo "===== 2. CLI HELP ====="
PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m app.cli.api_tokens --help

echo
echo "===== 3. CLI ENTRYPOINT REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  'app.cli.api_tokens\|api_tokens' . \
  --include='*.service' --include='*.sh' --include='*.md' \
  --include='*.toml' --include='*.cfg' 2>/dev/null | head -60 || true

echo
echo "TOKEN_CLI_INSPECTION_COMPLETE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN ISSUE VALIDATION ====="
sed -n '1,108p' app/services/api_tokens.py

echo
echo "===== 2. TOKEN LIST OUTPUT FIELDS ====="
sed -n '109,146p' app/services/api_tokens.py

echo
echo "===== 3. CLI SCOPE HELP TEXT ====="
grep -n -A5 -B3 '"--scopes"' app/cli/api_tokens.py

echo
echo "TOKEN_ISSUE_VALIDATION_INSPECTION_COMPLETE"
```

トークンを管理する CLI（第57部・第58部）が、すでに `read`・`analyze`・`approve` を扱えます。`issue_token()` は `approve` だけの権限も受け付け、有効期限は1〜365日で確かめています。CLI のヘルプの表示（`read,analyze`）が古いだけで、発行の処理には問題ありません。

## 4.2　発行する

| 項目 | 設定 |
|---|---|
| 名前 | `ai-defense-approval-operator` |
| 権限 | `approve` だけ |
| 有効期限 | 90日 |
| 保存先 | `/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt` |

秘密の値は画面に出さず、root だけが読めるファイル（`0600`）に保存します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python -m app.cli.api_tokens issue \
  --name ai-defense-approval-operator \
  --scopes approve \
  --expires-in-days 90 \
  --output /root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt
```

`TOKEN_ISSUED=YES` を確かめました。トークンの値が表示されても、貼り付けたり人に渡したりしないでください。

> **実行先：VM 230**

```bash
TOKEN_FILE=/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt

echo "===== APPROVAL TOKEN FILE METADATA ====="
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s bytes TYPE=%F' "$TOKEN_FILE"

echo
echo "===== PERMISSION CHECK ====="
if [ "$(stat -c '%U:%G:%a' "$TOKEN_FILE")" = "root:root:600" ] && [ -s "$TOKEN_FILE" ]; then
    echo "TOKEN_FILE_CHECK=PASS"
else
    echo "TOKEN_FILE_CHECK=FAIL"
fi
```

ファイルは `root:root`・`0600`・77バイトで、`TOKEN_FILE_CHECK=PASS` でした。既存のトークンの失効やサービスの再起動はしていません。

# おわりに

第76部で、操作の提案を承認・拒否する仕組みを作りました。

| 項目 | 結果 |
|---|---|
| 承認のサービス・API | `PENDING` から1回だけ `APPROVED`・`REJECTED`、二重の決定は `409` |
| 権限 | 新しい `approve` の権限（分析用のトークンでは承認できない） |
| 監査ログ | 承認した人（トークンの ID）・日時・操作 |
| テスト | 全92件 合格 |
| 承認専用のトークン | `ai-defense-approval-operator`（`approve`、90日）を発行 |
| 本番のサービス | 再起動していない（承認の API はまだ動いているプロセスに入っていない） |

次の第77部では、本番を止めずに、別のポートと一時的な DB で承認の API を確かめ、トークンの寿命のテストと承認の理由の記録を足します。
