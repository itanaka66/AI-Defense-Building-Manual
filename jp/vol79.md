---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第79部　実行のゲートウェイを本番の DB につなぎ、守りを強くする"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第79部です。第78部で、実行のゲートウェイと、本番の DB の `execution_records` のテーブルを作りました。ここでは次のことを行います。

1. 実行のゲートウェイを本番の DB で使うための接続の関数と、DB の初期化への組み込みを確かめる
2. 実行を始めるときに、承認の状態と承認した内容（操作の種類・IP・TTL）を確かめ直すようにする
3. 実行の流れ（キャンセル・時間切れ・復旧）に足りないものを洗い出し、実行の状態を増やすための DB の移行を作る

テストは一時的な SQLite だけを使い、本番の DB の移行・防御の操作・サービスの再起動はしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

> **注意：** 確認のコマンドは、`/opt/ai-defense-manager` に移ってから実行してください。構築時、作業のディレクトリが `/root` のままで、ファイルの検索がすべて失敗したことがありました。また、長いコマンドを一度に貼り付けると、出力が混ざることがありました。

# 第1章　本番の DB の接続をゲートウェイに足す

## 1.1　今の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY SOURCE ====="
sed -n '1,320p' app/services/execution_gateway.py

echo
echo "===== 2. DATABASE CONNECTION IMPLEMENTATION ====="
sed -n '75,130p' app/services/analysis_history.py

echo
echo "===== 3. APPROVAL TRANSACTION IMPLEMENTATION ====="
sed -n '1,260p' app/services/action_approval.py

echo
echo "===== 4. EXECUTION GATEWAY TEST COVERAGE ====="
grep -n -E \
  'def test_|BEGIN|commit|rollback|foreign_keys|audit_logs|claim_execution|start_execution|finish_execution' \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

既存の `_connect()` は、`sqlite3.Row`・外部キーの制約・5秒の待ち（busy timeout）を設定しています。ゲートウェイのトランザクションの作りは、本番の DB につなぐ土台として使えます。

## 1.2　接続の関数と初期化を足す

変えるのは、`app/services/execution_gateway.py`（本番の DB 用の3つの接続の関数）・`app/services/analysis_history.py`（`initialize_database()` で `execution_records` を作る）・`tests/test_execution_gateway.py` の3つです。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

# 1. Register execution schema in normal database initialization.
history_path = Path("app/services/analysis_history.py")
history = history_path.read_text()

old = '''def initialize_database() -> None:
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    with _connection() as conn:
        conn.execute("PRAGMA journal_mode = WAL")
        conn.executescript(SCHEMA)

        audit_columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
        }
        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
'''

new = '''def initialize_database() -> None:
    from app.services.execution_gateway import EXECUTION_SCHEMA

    DB_PATH.parent.mkdir(parents=True, exist_ok=True)

    with _connection() as conn:
        conn.execute("PRAGMA journal_mode = WAL")
        conn.executescript(SCHEMA)

        audit_columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(audit_logs)").fetchall()
        }
        if "reason" not in audit_columns:
            conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")

        conn.executescript(EXECUTION_SCHEMA)
'''

if old not in history:
    raise SystemExit("ABORT: initialize_database source did not match")
history_path.write_text(history.replace(old, new, 1))

# 2. Add production-DB wrappers using the existing connection manager.
gateway_path = Path("app/services/execution_gateway.py")
gateway = gateway_path.read_text()

if "def claim_execution_from_database(" in gateway:
    raise SystemExit("ABORT: database wrappers already exist")

gateway += '''

def claim_execution_from_database(proposal_id: str, executor_id: str) -> dict:
    """Claim an approved proposal using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return claim_execution(conn, proposal_id, executor_id)


def start_execution_from_database(execution_id: str, executor_id: str) -> dict:
    """Start a claimed execution using the application's configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return start_execution(conn, execution_id, executor_id)


def finish_execution_from_database(
    execution_id: str,
    executor_id: str,
    succeeded: bool,
) -> dict:
    """Record an executor-reported outcome using the configured database."""
    from app.services.analysis_history import _connection

    with _connection() as conn:
        return finish_execution(conn, execution_id, executor_id, succeeded)
'''
gateway_path.write_text(gateway)

# 3. Add isolated temporary-database integration tests.
test_path = Path("tests/test_execution_gateway.py")
tests = test_path.read_text()

if "class TestExecutionGatewayDatabaseIntegration" in tests:
    raise SystemExit("ABORT: integration tests already exist")

tests += '''

class TestExecutionGatewayDatabaseIntegration(unittest.TestCase):
    def test_database_initialization_creates_execution_schema_idempotently(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from app.services import analysis_history

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "initialization-test.db"
            with patch.object(analysis_history, "DB_PATH", db_path):
                analysis_history.initialize_database()
                analysis_history.initialize_database()

            conn = sqlite3.connect(db_path)
            try:
                columns = conn.execute(
                    'PRAGMA table_info("execution_records")'
                ).fetchall()
                self.assertEqual(
                    [row[1] for row in columns],
                    [
                        "execution_id", "proposal_id", "executor_id",
                        "action_type", "target_ip", "ttl_seconds",
                        "status", "claimed_at", "started_at", "completed_at",
                    ],
                )
                self.assertEqual(
                    conn.execute("PRAGMA integrity_check").fetchone()[0],
                    "ok",
                )
            finally:
                conn.close()

    def test_database_wrappers_use_isolated_configured_database(self):
        import sqlite3
        import tempfile
        from pathlib import Path
        from unittest.mock import patch
        from uuid import uuid4
        from app.services import analysis_history
        from app.services.execution_gateway import (
            initialize_execution_schema,
            claim_execution_from_database,
            start_execution_from_database,
            finish_execution_from_database,
        )

        with tempfile.TemporaryDirectory() as directory:
            db_path = Path(directory) / "gateway-test.db"
            proposal_id = str(uuid4())

            conn = sqlite3.connect(db_path)
            conn.execute("PRAGMA foreign_keys = ON")
            conn.executescript("""
                CREATE TABLE action_proposals (
                    proposal_id TEXT PRIMARY KEY,
                    status TEXT NOT NULL,
                    action_type TEXT NOT NULL,
                    target_ip TEXT,
                    ttl_seconds INTEGER,
                    requires_human_approval INTEGER NOT NULL
                );
                CREATE TABLE action_approvals (
                    proposal_id TEXT PRIMARY KEY,
                    decision TEXT NOT NULL
                );
                CREATE TABLE audit_logs (
                    audit_id INTEGER PRIMARY KEY AUTOINCREMENT,
                    occurred_at TEXT NOT NULL,
                    actor TEXT NOT NULL,
                    action TEXT NOT NULL,
                    target_type TEXT NOT NULL,
                    target_id TEXT NOT NULL,
                    reason TEXT
                );
            """)
            initialize_execution_schema(conn)
            conn.execute(
                """INSERT INTO action_proposals
                   VALUES (?, 'approved', 'notify', NULL, NULL, 1)""",
                (proposal_id,),
            )
            conn.execute(
                "INSERT INTO action_approvals VALUES (?, 'approved')",
                (proposal_id,),
            )
            conn.commit()
            conn.close()

            with patch.object(analysis_history, "DB_PATH", db_path):
                claimed = claim_execution_from_database(
                    proposal_id, "integration-test-executor"
                )
                self.assertEqual(claimed["status"], "claimed")

                started = start_execution_from_database(
                    claimed["execution_id"], "integration-test-executor"
                )
                self.assertEqual(started["status"], "executing")

                finished = finish_execution_from_database(
                    claimed["execution_id"],
                    "integration-test-executor",
                    True,
                )
                self.assertEqual(finished["status"], "succeeded")

            conn = sqlite3.connect(db_path)
            try:
                status = conn.execute(
                    "SELECT status FROM execution_records WHERE proposal_id = ?",
                    (proposal_id,),
                ).fetchone()[0]
                audit_count = conn.execute(
                    "SELECT COUNT(*) FROM audit_logs"
                ).fetchone()[0]
                self.assertEqual(status, "succeeded")
                self.assertEqual(audit_count, 3)
            finally:
                conn.close()
'''

test_path.write_text(tests)

print("SOURCE_CHANGES=APPLIED")
print("FILES=3")
PY

PATCH_EXIT=$?
if [ "$PATCH_EXIT" -ne 0 ]; then
  echo "PATCH=FAILED"
  exit "$PATCH_EXIT"
fi

echo
echo "===== 1. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 2. TARGETED TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v || exit 1

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v || exit 1

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

> **注意：** 構築時、このあと確かめると、3つのファイルにはすでに変更が反映されていました。このスクリプトは最初に元のソースと一致するかを確かめるので、反映済みの状態で実行し直すと、何も書き込まずに止まります。

## 1.3　反映を確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== INITIALIZE_DATABASE ====="
sed -n '108,130p' app/services/analysis_history.py

echo "===== EXECUTION GATEWAY END ====="
tail -45 app/services/execution_gateway.py

echo "===== TEST FILE END ====="
tail -20 tests/test_execution_gateway.py

echo "===== SERVICE ====="
systemctl is-active ai-defense-manager.service
```

`initialize_database()` が `EXECUTION_SCHEMA` を作る処理を含み、`execution_gateway.py` に本番の DB 用の3つの関数があることを確かめました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPILE CHECK ====="
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py || exit 1

echo
echo "===== 2. EXECUTION GATEWAY TESTS ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_execution_gateway -v || exit 1

echo
echo "===== 3. FULL TEST SUITE ====="
PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python -m unittest discover \
  -s tests -p 'test_*.py' -v || exit 1

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/analysis_history.py \
  app/services/execution_gateway.py \
  tests/test_execution_gateway.py

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

| 項目 | 結果 |
|---|---|
| Python のコンパイル | 合格 |
| 実行のゲートウェイのテスト | 17件 合格 |
| 全テスト | **133件 合格** |
| 一時的な DB の初期化のやり直し（何度でも同じ結果） | 合格 |

# 第2章　実行を始めるときに確かめ直す

## 2.1　安全の監査

実際の防御の操作を足す前に、承認のあとの書き換えの防止・承認の取り消し・実行の中断と回復・テストの範囲を確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY ====="
sed -n '1,360p' app/services/execution_gateway.py

echo
echo "===== 2. APPROVAL SERVICE ====="
sed -n '1,280p' app/services/action_approval.py

echo
echo "===== 3. EXECUTION DATABASE SCHEMA ====="
grep -n -A30 -B5 -E \
  'CREATE TABLE IF NOT EXISTS (action_proposals|action_approvals|execution_records)|CREATE TABLE IF NOT EXISTS audit_logs' \
  app/services/analysis_history.py

echo
echo "===== 4. EXECUTION TESTS ====="
sed -n '1,360p' tests/test_execution_gateway.py

echo
echo "===== 5. RELATED STATE / CANCELLATION SEARCH ====="
grep -R -n -E \
  'cancel_execution|revoke_approval|execution.*timeout|expires_at|expires.*ttl|execution_records|status.*executing' \
  app tests --include='*.py' \
  --exclude-dir='__pycache__' | head -160

echo
echo "===== 6. SERVICE STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== EXECUTION GATEWAY: COMPLETE SOURCE ====="
nl -ba app/services/execution_gateway.py | sed -n '1,340p'

echo
echo "===== APPROVAL API: COMPLETE SOURCE ====="
nl -ba app/api/approvals.py | sed -n '1,260p'

echo
echo "===== ACTION PROPOSAL CREATION AND PERSISTENCE ====="
grep -R -n -A35 -B15 -E \
  'action_proposals|action_approvals|ActionProposal\(' \
  app --include='*.py' --exclude-dir='__pycache__' | head -300
```

| 問題 | 内容 |
|---|---|
| 実行を始めるときに承認を確かめ直さない | `start_execution()` は `execution_records` しか見ない。提案や承認の状態が変わっても `executing` に進むおそれがある |
| 承認した内容と実行の内容を照らし合わせない | `claim_execution()` は IP・TTL・操作の種類を実行の記録に写すが、`start_execution()` で元の提案と一致するかを確かめていない |
| 承認の取り消しが無い | 承認・拒否だけで、承認した提案を取り消せない |

## 2.2　確かめ直しを足す

DB のスキーマは変えず、`app/services/execution_gateway.py` と `tests/test_execution_gateway.py` の2つだけを変えます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

python3 - <<'PY'
from pathlib import Path

source_path = Path("app/services/execution_gateway.py")
source = source_path.read_text()

old = '''        row = conn.execute(
            """
            SELECT executor_id, status
            FROM execution_records
            WHERE execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError("Execution record not found")
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")
'''

new = '''        row = conn.execute(
            """
            SELECT
                e.executor_id, e.status, e.proposal_id,
                e.action_type, e.target_ip, e.ttl_seconds,
                p.status AS proposal_status,
                p.action_type AS proposal_action_type,
                p.target_ip AS proposal_target_ip,
                p.ttl_seconds AS proposal_ttl_seconds,
                p.requires_human_approval,
                a.decision
            FROM execution_records AS e
            JOIN action_proposals AS p ON p.proposal_id = e.proposal_id
            JOIN action_approvals AS a ON a.proposal_id = p.proposal_id
            WHERE e.execution_id = ?
            """,
            (execution_id,),
        ).fetchone()

        if row is None:
            raise ExecutionIntegrityError(
                "Execution, proposal, or approval record not found"
            )
        if row["executor_id"] != executor_id:
            raise ExecutionIntegrityError("Executor identity mismatch")
        if row["status"] != "claimed":
            raise ExecutionConflictError("Execution is not in claimed state")
        if row["proposal_status"] != "approved" or row["decision"] != "approved":
            raise ProposalNotApprovedError(
                "Proposal and approval must remain approved until execution starts"
            )
        if row["requires_human_approval"] != 1:
            raise ExecutionIntegrityError("Human approval is no longer enforced")
        if (
            row["action_type"] != row["proposal_action_type"]
            or row["target_ip"] != row["proposal_target_ip"]
            or row["ttl_seconds"] != row["proposal_ttl_seconds"]
        ):
            raise ExecutionIntegrityError(
                "Approved proposal details differ from the claimed execution"
            )

        _validate_action(row)
'''

if source.count(old) != 1:
    raise SystemExit("ABORT: start_execution block did not match exactly once")

test_path = Path("tests/test_execution_gateway.py")
tests = test_path.read_text()
marker = "    def test_cannot_finish_before_start(self):\n"

new_tests = '''    def test_start_rejects_proposal_that_is_no_longer_approved(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET status = 'rejected' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ProposalNotApprovedError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_approval_that_is_no_longer_approved(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_approvals SET decision = 'rejected' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ProposalNotApprovedError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_target_ip(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET target_ip = '1.1.1.1' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_ttl(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET ttl_seconds = 600 WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

    def test_start_rejects_changed_action_type(self):
        self.add_proposal()
        claimed = self.claim()
        self.conn.execute(
            "UPDATE action_proposals SET action_type = 'notify' WHERE proposal_id = ?",
            (self.proposal_id,),
        )
        self.conn.commit()
        with self.assertRaises(ExecutionIntegrityError):
            start_execution(self.conn, claimed["execution_id"], "test-executor")
        self.assertEqual(
            self.conn.execute("SELECT status FROM execution_records").fetchone()[0],
            "claimed",
        )

'''

if tests.count(marker) != 1:
    raise SystemExit("ABORT: test insertion point did not match exactly once")

source_path.write_text(source.replace(old, new, 1))
test_path.write_text(tests.replace(marker, new_tests + marker, 1))
print("SOURCE_CHANGE=APPLIED")
print("TEST_CHANGE=APPLIED")
PY

RESULT=$?
[ "$RESULT" -eq 0 ] || exit "$RESULT"

echo
echo "===== COMPILE CHECK ====="
venv/bin/python -m py_compile app/services/execution_gateway.py tests/test_execution_gateway.py
[ "$?" -eq 0 ] || exit 1

echo
echo "===== TARGETED TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_execution_gateway -v
[ "$?" -eq 0 ] || exit 1

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
```

| 項目 | 結果 |
|---|---|
| 実行のゲートウェイのテスト | 22件 合格 |
| 全テスト | **138件 合格** |

実行を始めるときに、次のことを確かめ直すようになりました。

1. 提案と承認の両方が今も `approved` であること
2. 人間の承認が今も必須であること
3. 操作の種類・対象の IP・TTL が、確保したときの実行の記録と一致すること
4. 確かめに失敗したときは、実行の状態を `claimed` のまま残すこと

# 第3章　実行の状態を増やす

## 3.1　足りないもの

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION GATEWAY ====="
grep -nE '^def |^class |status|claimed|executing|succeeded|failed|ttl|timeout|cancel|expire|recover|rollback' \
  app/services/execution_gateway.py

echo
echo "===== 2. APPROVAL SERVICE ====="
grep -nE '^def |^class |approved|rejected|pending|cancel|revoke|rollback' \
  app/services/action_approval.py

echo
echo "===== 3. API ROUTES ====="
grep -RInE 'approve|reject|cancel|revoke|execution|timeout|expire|recover' \
  app/api app/main.py --include='*.py'

echo
echo "===== 4. EXECUTION TEST COVERAGE ====="
grep -nE '^    def test_|cancel|revoke|timeout|expire|recover|finish|start|claim' \
  tests/test_execution_gateway.py

echo
echo "===== 5. RELATED EXECUTION / TTL IMPLEMENTATIONS ====="
grep -RInE 'execution_records|finish_execution|start_execution|claim_execution|ttl_seconds|expires_at|unblock|firewall' \
  app tests --include='*.py' | head -240

echo
echo "===== 6. SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

| 課題 | 今 | 必要な対応 |
|---|---|---|
| 実行のキャンセル | 無い | `claimed`・`executing` の取り消し |
| 承認の取り消し | 無い | 承認の状態と実行の状態を連動させる |
| 時間切れ | 無い | 実行の期限・異常な終わりを見つける |
| 回復 | 無い | `executing` のまま残った記録を回復する |
| TTL の自動の解除 | 無い | 遮断を解くスケジューラと失敗の処理 |
| 実行の結果の検証 | 呼び出した側の報告を記録するだけ | 外部の実行の結果と照らし合わせる |

特に、`finish_execution()` は実際のファイアウォールの操作が成功したかを確かめていません。呼び出した側が成功と報告すれば `succeeded` になります。まず実行の状態のモデルを広げます。

## 3.2　DB の制約

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== 2. DATABASE INITIALIZATION ====="
grep -nE '^def initialize_database|^def |CREATE TABLE|ALTER TABLE|PRAGMA|EXECUTION_SCHEMA|executescript' \
  app/services/analysis_history.py

echo
echo "===== 3. DATABASE MIGRATION IMPLEMENTATION ====="
sed -n '1,150p' app/services/analysis_history.py

echo
echo "===== 4. EXECUTION GATEWAY TRANSACTION HANDLING ====="
sed -n '120,380p' app/services/execution_gateway.py

echo
echo "===== 5. EXECUTION SCHEMA TESTS ====="
sed -n '270,430p' tests/test_execution_gateway.py

echo
echo "===== 6. DATABASE BACKUP DIRECTORY METADATA ====="
stat -c '%A %U:%G %n' /root/ai-defense-manager-backups 2>/dev/null || true
```

`execution_records.status` には、SQLite の `CHECK` の制約がありました。

```sql
CHECK (
    status IN ('claimed', 'executing', 'succeeded', 'failed')
)
```

Python のコードだけで `cancelled` などを足しても、DB が更新を拒否します。SQLite の `ALTER TABLE` では制約を変えられないので、テーブルを作り直す方式で移行します。

## 3.3　移行を作って一時的な DB で試す

新しく `cancel_requested`（停止の要求）・`cancelled`（取り消し済み）・`timed_out`（時間切れ）・`recovery_required`（復旧が要る）を許すようにします。既存の4つの状態とすべての記録を残します。変えるのは、`execution_gateway.py`（状態の定義・テーブルの作り直しの移行・二重の移行の防止）・`analysis_history.py`（初期化のときに移行を呼ぶ）・`tests/test_execution_gateway.py` の3つです。

> **実行先：VM 230**

```bash
sudo -i
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY EXECUTION STATE MIGRATION ====="
python3 - <<'PY'
from pathlib import Path

gateway = Path("app/services/execution_gateway.py")
history = Path("app/services/analysis_history.py")
tests = Path("tests/test_execution_gateway.py")

s = gateway.read_text()

old_status = """    status TEXT NOT NULL CHECK (
        status IN ('claimed', 'executing', 'succeeded', 'failed')
    ),"""
new_status = """    status TEXT NOT NULL CHECK (
        status IN (
            'claimed', 'executing', 'cancel_requested', 'cancelled',
            'timed_out', 'recovery_required', 'succeeded', 'failed'
        )
    ),"""

if old_status not in s:
    raise SystemExit("STOP: original execution status constraint not found")
s = s.replace(old_status, new_status, 1)

marker = "\ndef _validate_uuid("
if marker not in s:
    raise SystemExit("STOP: migration insertion point not found")

migration = '''

def migrate_execution_schema(conn: sqlite3.Connection) -> None:
    """Safely extend execution status constraints while preserving all rows."""
    conn.execute("PRAGMA foreign_keys = ON")

    table = conn.execute(
        "SELECT sql FROM sqlite_master "
        "WHERE type = 'table' AND name = 'execution_records'"
    ).fetchone()

    if table is None:
        conn.execute(EXECUTION_SCHEMA)
        return

    sql = (table[0] or "").lower()
    required = (
        "'cancel_requested'", "'cancelled'",
        "'timed_out'", "'recovery_required'",
    )
    if all(value in sql for value in required):
        return

    columns = (
        "execution_id, proposal_id, executor_id, action_type, "
        "target_ip, ttl_seconds, status, claimed_at, started_at, completed_at"
    )

    new_table_sql = EXECUTION_SCHEMA.replace(
        "CREATE TABLE IF NOT EXISTS execution_records",
        "CREATE TABLE execution_records_new",
        1,
    )

    try:
        conn.execute("BEGIN IMMEDIATE")
        conn.execute(new_table_sql)
        conn.execute(
            f"INSERT INTO execution_records_new ({columns}) "
            f"SELECT {columns} FROM execution_records"
        )
        conn.execute("DROP TABLE execution_records")
        conn.execute(
            "ALTER TABLE execution_records_new RENAME TO execution_records"
        )

        violations = conn.execute("PRAGMA foreign_key_check").fetchall()
        if violations:
            raise ExecutionIntegrityError(
                "Foreign-key violations detected during execution migration"
            )

        conn.commit()
    except Exception:
        conn.rollback()
        raise

'''
s = s.replace(marker, migration + marker, 1)
gateway.write_text(s)

h = history.read_text()
old_import = "    from app.services.execution_gateway import EXECUTION_SCHEMA"
new_import = "    from app.services.execution_gateway import migrate_execution_schema"
if old_import not in h:
    raise SystemExit("STOP: expected execution schema import not found")
h = h.replace(old_import, new_import, 1)

old_call = "        conn.executescript(EXECUTION_SCHEMA)"
if old_call not in h:
    raise SystemExit("STOP: expected execution schema initialization not found")
h = h.replace(old_call, "        migrate_execution_schema(conn)", 1)
history.write_text(h)

test_text = r'''

class TestExecutionStateMigration(unittest.TestCase):
    def setUp(self):
        import sqlite3
        from app.services.execution_gateway import migrate_execution_schema

        self.sqlite3 = sqlite3
        self.migrate = migrate_execution_schema
        self.conn = sqlite3.connect(":memory:")
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.executescript("""
            CREATE TABLE action_proposals (
                proposal_id TEXT PRIMARY KEY
            );
            CREATE TABLE execution_records (
                execution_id TEXT PRIMARY KEY,
                proposal_id TEXT NOT NULL UNIQUE,
                executor_id TEXT NOT NULL,
                action_type TEXT NOT NULL,
                target_ip TEXT,
                ttl_seconds INTEGER,
                status TEXT NOT NULL CHECK (
                    status IN ('claimed', 'executing', 'succeeded', 'failed')
                ),
                claimed_at TEXT NOT NULL,
                started_at TEXT,
                completed_at TEXT,
                FOREIGN KEY (proposal_id)
                    REFERENCES action_proposals(proposal_id)
            );
            INSERT INTO action_proposals VALUES ('proposal-1');
            INSERT INTO execution_records VALUES (
                'execution-1', 'proposal-1', 'test-executor',
                'notify', NULL, NULL, 'succeeded',
                '2026-01-01T00:00:00+00:00',
                '2026-01-01T00:00:01+00:00',
                '2026-01-01T00:00:02+00:00'
            );
        """)

    def tearDown(self):
        self.conn.close()

    def test_migration_preserves_existing_record(self):
        self.migrate(self.conn)
        row = self.conn.execute(
            "SELECT * FROM execution_records WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "execution-1")
        self.assertEqual(row[6], "succeeded")
        self.assertEqual(row[7], "2026-01-01T00:00:00+00:00")
        self.assertEqual(row[8], "2026-01-01T00:00:01+00:00")
        self.assertEqual(row[9], "2026-01-01T00:00:02+00:00")

    def test_new_states_are_accepted(self):
        self.migrate(self.conn)
        for state in (
            "cancel_requested", "cancelled",
            "timed_out", "recovery_required",
        ):
            self.conn.execute(
                "UPDATE execution_records SET status=? "
                "WHERE execution_id='execution-1'",
                (state,),
            )
            self.assertEqual(
                self.conn.execute(
                    "SELECT status FROM execution_records "
                    "WHERE execution_id='execution-1'"
                ).fetchone()[0],
                state,
            )

    def test_invalid_state_is_rejected(self):
        self.migrate(self.conn)
        with self.assertRaises(self.sqlite3.IntegrityError):
            self.conn.execute(
                "UPDATE execution_records SET status='invalid' "
                "WHERE execution_id='execution-1'"
            )

    def test_migration_is_idempotent(self):
        self.migrate(self.conn)
        self.migrate(self.conn)
        self.assertEqual(
            self.conn.execute(
                "SELECT COUNT(*) FROM execution_records"
            ).fetchone()[0],
            1,
        )

    def test_foreign_key_integrity_is_preserved(self):
        self.migrate(self.conn)
        self.assertEqual(
            self.conn.execute("PRAGMA foreign_key_check").fetchall(),
            [],
        )

    def test_failed_migration_rolls_back(self):
        self.conn.execute("""
            CREATE TABLE execution_records_new (
                collision INTEGER
            )
        """)
        self.conn.commit()

        with self.assertRaises(self.sqlite3.OperationalError):
            self.migrate(self.conn)

        row = self.conn.execute(
            "SELECT status FROM execution_records "
            "WHERE execution_id='execution-1'"
        ).fetchone()
        self.assertEqual(row[0], "succeeded")

        original = self.conn.execute(
            "SELECT sql FROM sqlite_master "
            "WHERE type='table' AND name='execution_records'"
        ).fetchone()[0]
        self.assertIn("'failed'", original)
        self.assertNotIn("'cancelled'", original)
'''

existing = tests.read_text()
if "class TestExecutionStateMigration" in existing:
    raise SystemExit("STOP: migration tests already exist; no test changes made")
tests.write_text(existing + test_text)

print("SOURCE_CHANGES=APPLIED")
print("FILES=3")
PY

if [ $? -ne 0 ]; then
    echo "PATCH_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
    app/services/execution_gateway.py \
    app/services/analysis_history.py \
    tests/test_execution_gateway.py || exit 1

echo
echo "===== 3. TARGETED MIGRATION TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
    tests.test_execution_gateway.TestExecutionStateMigration -v || exit 1

echo
echo "===== 4. TARGETED EXECUTION GATEWAY TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
    tests.test_execution_gateway -v || exit 1

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover \
    -s tests -p 'test_*.py' -v
```

| 項目 | 結果 |
|---|---|
| 移行のテスト | 6件 合格 |
| 実行のゲートウェイのテスト | 28件 合格 |
| 全テスト | **144件 合格** |

既存の記録と日時が残ること、新しい4つの状態を登録できること、不正な状態を拒否すること、外部キーの整合、二重の移行に耐えること、移行に失敗したときのロールバックを確かめました。**本番の DB の移行は、まだ行っていません。**

# おわりに

第79部で、実行のゲートウェイを本番の DB で使える形にし、守りを強くしました。

| 項目 | 結果 |
|---|---|
| 本番の DB の接続 | 3つの接続の関数と、初期化での `execution_records` の作成 |
| 実行を始めるとき | 承認の状態と、操作の種類・IP・TTL の一致を確かめ直す |
| 実行の状態 | `cancel_requested`・`cancelled`・`timed_out`・`recovery_required` を追加（一時的な DB で確認） |
| テスト | 全144件 合格 |

次の第80部では、キャンセル・時間切れ・復旧の処理を作ります。
