---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第77部　承認の API を隔離して確かめ、承認の理由を残す"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第77部です。第76部で、操作の提案を承認・拒否する仕組みと、承認専用のトークンを作りました。構築時は、本番の `ai-defense-manager.service` を**再起動しない**ことを条件にして進めています。ここでは次のことを行います。

1. 動いている API に承認の API が入っていないことを確かめる
2. 本番とは別のプロセス・別のポート・一時的な DB で、承認の API を HTTP で確かめる
3. API トークンの寿命（期限切れ・失効など）のテストを足す
4. 承認・拒否の理由を監査ログに残せるようにし、本番の DB に列を足す

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　動いている API を確かめる

## 1.1　プロセスとソース

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. SERVICE PROCESS STATE ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts -p ExecMainStartTimestamp

echo
echo "===== 2. UVICORN PROCESS START TIMES ====="
ps -eo pid,ppid,lstart,comm,args \
  | awk 'NR==1 || /uvicorn/ {print}' \
  | sed -E 's/(--[^ ]*(token|password|secret)[^ ]*)=[^ ]+/\1=[REDACTED]/Ig'

echo
echo "===== 3. APPROVAL ROUTE SOURCE REGISTRATION ====="
grep -n -E 'approvals_router|include_router' app/main.py

echo
echo "===== 4. APPROVAL ROUTE DEFINITIONS ====="
grep -n -E '@router\.(post|get)|prefix=|require_scope' app/api/approvals.py

echo
echo "===== 5. SOURCE FILE MODIFICATION TIMES ====="
stat -c '%n | modified=%y | owner=%U:%G | mode=%a' \
  app/main.py app/api/approvals.py app/services/action_approval.py

echo
echo "===== 6. LISTENING SOCKET ====="
ss -ltnp '( sport = :8000 )'

echo
echo "READ_ONLY_RUNTIME_DISCOVERY_COMPLETE"
```

| 項目 | 状態 |
|---|---|
| Uvicorn の PID | `729`（11月24日 21:03 UTC に起動したまま、再起動0回） |
| 待ち受け | `127.0.0.1:8000` |
| 承認の API のソース | 11月27日に更新、`main.py` に登録済み |

## 1.2　ルートがあるか

> **実行先：VM 230**

```bash
echo "===== LIVE API ROUTE CHECK ====="

curl --silent --show-error --fail \
  --max-time 5 \
  http://127.0.0.1:8000/openapi.json \
  | python3 -c '
import json
import sys

data = json.load(sys.stdin)
paths = data.get("paths", {})

approval_paths = sorted(
    path for path in paths
    if path.startswith("/api/v1/approvals")
)

print("APPROVAL_ROUTE_COUNT=", len(approval_paths))
for path in approval_paths:
    print("LIVE_ROUTE=", path)

print("APPROVAL_ROUTES_LOADED=", "YES" if approval_paths else "NO")
'

echo
echo "===== LIVE ROUTE CHECK COMPLETE ====="
```

`/openapi.json` は `404` でした。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. FASTAPI APPLICATION CONFIGURATION ====="
sed -n '70,145p' app/main.py

echo
echo "===== 2. OPENAPI AND DOCS CONFIGURATION ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'FastAPI\(|openapi_url|docs_url|redoc_url|include_in_schema' \
  app

echo
echo "===== 3. ROUTER PREFIXES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'APIRouter\(.*prefix|@router\.(get|post|put|delete)' \
  app/api

echo
echo "FASTAPI_ROUTE_CONFIGURATION_INSPECTION_COMPLETE"
```

`app/main.py` は `docs_url=None`・`redoc_url=None`・`openapi_url=None` で、OpenAPI の仕様書を意図して出さない設定です（第57部）。`404` は正しい動きです。そこで、認証を付けずに承認の API に直接アクセスします。ルートがあって認証がかかれば `401`、無ければ `404` になります。

> **実行先：VM 230**

```bash
echo "===== LIVE APPROVAL ROUTE PROBE ====="

for action in approve reject; do
    echo
    echo "--- POST /api/v1/approvals/00000000-0000-4000-8000-000000000001/$action ---"

    curl --silent --show-error \
      --max-time 5 \
      --output /dev/null \
      --write-out 'HTTP_STATUS=%{http_code}\n' \
      --request POST \
      "http://127.0.0.1:8000/api/v1/approvals/00000000-0000-4000-8000-000000000001/$action"
done

echo
echo "===== HEALTH CHECK ====="
curl --silent --show-error --max-time 5 \
  --write-out '\nHTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "LIVE_APPROVAL_ROUTE_PROBE_COMPLETE"
```

| 確認 | 結果 |
|---|---|
| `/health` | `200` |
| `/approve` | `404` |
| `/reject` | `404` |

**動いているプロセス（PID 729）は11月24日に起動したままで、11月27日に足した承認の API を読み込んでいません。** 本番で使うには、新しいプロセスに反映する必要があります。

# 第2章　承認の API を隔離して確かめる

## 2.1　DB の場所の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE PATH CONFIGURATION ====="
grep -n -E 'DB_PATH|DATABASE|sqlite3.connect|_connection' \
  app/services/analysis_history.py app/services/api_tokens.py

echo
echo "===== 2. APPLICATION SETTINGS DEFINITIONS ====="
sed -n '1,240p' app/core/config.py

echo
echo "===== 3. TEST DATABASE ISOLATION PATTERNS ====="
grep -R -n --include='test_*.py' \
  -E 'TemporaryDirectory|:memory:|DB_PATH|_connection|patch\(' \
  tests | head -160

echo
echo "===== 4. APPROVAL SERVICE DATABASE DEPENDENCY ====="
sed -n '1,240p' app/services/action_approval.py

echo
echo "===== 5. TOKEN SERVICE DATABASE DEPENDENCY ====="
sed -n '1,110p' app/services/api_tokens.py

echo
echo "ISOLATED_TEST_ENVIRONMENT_DISCOVERY_COMPLETE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. ANALYSIS HISTORY CONNECTION ====="
sed -n '1,145p' app/services/analysis_history.py

echo
echo "===== 2. DATABASE INITIALIZATION SCHEMA ====="
sed -n '145,280p' app/services/analysis_history.py

echo
echo "===== 3. TOKEN AUTHENTICATION IMPLEMENTATION ====="
sed -n '140,240p' app/services/api_tokens.py

echo
echo "===== 4. API AUTH DEPENDENCY ====="
sed -n '1,180p' app/core/api_auth.py

echo
echo "===== 5. APPROVAL TEST DATABASE SCHEMA ====="
sed -n '1,90p' tests/test_action_approval.py

echo
echo "ISOLATED_DATABASE_SCHEMA_INSPECTION_COMPLETE"
```

`analysis_history.DB_PATH` は決まったパスで、環境変数では切り替えられません。また、承認と API トークンは、それぞれ自分の DB の接続の関数を持っています。別のポートで Uvicorn を起動するだけでは、本番の DB につながってしまうおそれがあります。そこで、アプリケーションを読み込む前に `app.services.analysis_history.DB_PATH` を一時的な DB に差し替えます。これで、分析の履歴・承認の記録・API トークンの認証・監査ログが、すべて一時的な DB を使います。

## 2.2　隔離して起動して確かめる

| 項目 | 本番 | 隔離した環境 |
|---|---|---|
| 待ち受け | `127.0.0.1:8000`（PID 729） | `127.0.0.1:18000` |
| DB | 本番の DB | `/tmp` の下に新しく作る |
| トークン | 本番のトークン | 一時的に発行した `approve` だけ・`read` だけのトークン |

終わったら、隔離した Uvicorn のプロセスを止め、一時的なディレクトリを消します。秘密の値・本番の DB の中身は表示しません。防御の操作もしません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

umask 077

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
import json
import os
import shutil
import socket
import sqlite3
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from pathlib import Path
from uuid import uuid4

ROOT = Path("/opt/ai-defense-manager")
PYTHON = str(ROOT / "venv/bin/python")
PORT = 18000
BASE = f"http://127.0.0.1:{PORT}"

os.umask(0o077)
sys.path.insert(0, str(ROOT))

temp_dir = Path(tempfile.mkdtemp(prefix="aidm-approval-isolated-"))
os.chmod(temp_dir, 0o700)

db_path = temp_dir / "isolated-test.db"
launcher = temp_dir / "isolated_server.py"
server_log = temp_dir / "server.log"

server = None
log_stream = None
exit_code = 0

try:
    # Ensure the approved isolated port is available.
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        sock.bind(("127.0.0.1", PORT))

    # Redirect application DB references before importing dependent modules.
    import app.services.analysis_history as history
    history.DB_PATH = db_path

    import app.services.api_tokens as tokens
    tokens.DB_PATH = db_path

    history.initialize_database()
    tokens.initialize_api_token_store()

    approval_token_id, approval_token = tokens.issue_token(
        "isolated-approval-test",
        {"approve"},
        1,
    )
    read_token_id, read_token = tokens.issue_token(
        "isolated-read-test",
        {"read"},
        1,
    )

    # Seed only the isolated database with two pending proposals.
    proposal_approve = str(uuid4())
    proposal_reject = str(uuid4())
    run_approve = str(uuid4())
    run_reject = str(uuid4())

    with sqlite3.connect(db_path) as conn:
        conn.execute("PRAGMA foreign_keys=ON")

        for run_id in (run_approve, run_reject):
            conn.execute(
                """
                INSERT INTO analysis_runs (
                    run_id, request_id, created_at, severity, confidence,
                    summary, recommended_action, reasoning, evidence_count,
                    status
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    run_id, str(uuid4()), "2026-11-27T00:00:00+00:00",
                    "high", 0.95, "isolated test", "temporary_block_ip",
                    "isolated verification only", 2, "completed",
                ),
            )

        for proposal_id, run_id in (
            (proposal_approve, run_approve),
            (proposal_reject, run_reject),
        ):
            conn.execute(
                """
                INSERT INTO action_proposals (
                    proposal_id, run_id, action_type, target_ip,
                    ttl_seconds, requires_human_approval, status, created_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    proposal_id, run_id, "temporary_block_ip",
                    "192.0.2.10", 60, 1, "pending",
                    "2026-11-27T00:00:00+00:00",
                ),
            )
            conn.execute(
                """
                INSERT INTO action_approvals (
                    approval_id, proposal_id, decision
                ) VALUES (?, ?, ?)
                """,
                (str(uuid4()), proposal_id, "pending"),
            )

    # This child process patches DB_PATH before importing app.main.
    launcher.write_text(
        """
import sys
from pathlib import Path

sys.path.insert(0, "/opt/ai-defense-manager")

import app.services.analysis_history as history
history.DB_PATH = Path(sys.argv[1])

import app.services.api_tokens as tokens
tokens.DB_PATH = history.DB_PATH

import uvicorn
from app.main import app

uvicorn.run(
    app,
    host="127.0.0.1",
    port=18000,
    log_level="warning",
    access_log=False,
)
""".strip() + "\n",
        encoding="utf-8",
    )
    os.chmod(launcher, 0o600)

    log_stream = open(server_log, "w", encoding="utf-8")
    server = subprocess.Popen(
        [PYTHON, str(launcher), str(db_path)],
        cwd=str(ROOT),
        stdin=subprocess.DEVNULL,
        stdout=log_stream,
        stderr=subprocess.STDOUT,
        close_fds=True,
        start_new_session=True,
    )

    def request(method, path, token=None):
        headers = {}
        if token is not None:
            headers["Authorization"] = f"Bearer {token}"

        req = urllib.request.Request(
            BASE + path,
            method=method,
            headers=headers,
        )
        try:
            with urllib.request.urlopen(req, timeout=4) as response:
                return response.status, response.read()
        except urllib.error.HTTPError as exc:
            return exc.code, exc.read()

    # Wait for isolated application startup.
    ready = False
    for _ in range(80):
        if server.poll() is not None:
            break
        try:
            status, _ = request("GET", "/health")
            if status == 200:
                ready = True
                break
        except Exception:
            time.sleep(0.1)

    if not ready:
        raise RuntimeError("Isolated Uvicorn did not become ready")

    print("ISOLATED_SERVER=READY")
    print("ISOLATED_PORT=18000")
    print("PRODUCTION_PORT=8000_UNTOUCHED")
    print("PRODUCTION_DATABASE=UNTOUCHED")

    tests = []

    # Unauthenticated request must be rejected.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/approve",
    )
    tests.append(("unauthenticated_401", status == 401, status))

    # Read-only token must not authorize approval.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/approve",
        read_token,
    )
    tests.append(("read_scope_denied_403", status == 403, status))

    # Approve using isolated approve-only token.
    status, body = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/approve",
        approval_token,
    )
    response = json.loads(body) if body else {}
    tests.append((
        "approval_success_200",
        status == 200 and response.get("decision") == "approved",
        status,
    ))

    # A second decision for the same proposal must conflict.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{proposal_approve}/reject",
        approval_token,
    )
    tests.append(("duplicate_decision_409", status == 409, status))

    # Reject the second isolated proposal.
    status, body = request(
        "POST",
        f"/api/v1/approvals/{proposal_reject}/reject",
        approval_token,
    )
    response = json.loads(body) if body else {}
    tests.append((
        "rejection_success_200",
        status == 200 and response.get("decision") == "rejected",
        status,
    ))

    # Unknown proposal must return 404.
    status, _ = request(
        "POST",
        f"/api/v1/approvals/{uuid4()}/approve",
        approval_token,
    )
    tests.append(("unknown_proposal_404", status == 404, status))

    print("===== ISOLATED API TEST RESULTS =====")
    for name, passed, status in tests:
        print(f"{name}={'PASS' if passed else 'FAIL'} HTTP={status}")

    passed_count = sum(1 for _, passed, _ in tests if passed)
    print(f"TESTS_PASSED={passed_count}/{len(tests)}")

    if passed_count != len(tests):
        exit_code = 1

except Exception as exc:
    print("ISOLATED_TEST_ERROR=", type(exc).__name__)
    exit_code = 1

finally:
    # Stop only the exact isolated process started by this script.
    if server is not None:
        if server.poll() is None:
            server.terminate()
            try:
                server.wait(timeout=5)
            except subprocess.TimeoutExpired:
                server.kill()
                server.wait(timeout=5)

        print("ISOLATED_SERVER_STOPPED=", server.poll() is not None)

    if log_stream is not None:
        log_stream.close()

    # Remove only the temporary directory created by this run.
    shutil.rmtree(temp_dir)
    print("ISOLATED_TEMP_DATA_REMOVED=YES")

print("PRODUCTION_SERVICE_RESTARTED=NO")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_USED=NO")
print("DEFENSIVE_ACTION_EXECUTED=NO")
print("ISOLATED_VERIFICATION_EXIT=", exit_code)

sys.exit(exit_code)
PY
```

| 確かめた項目 | 結果 |
|---|---|
| 認証なし | `401` |
| `read` の権限での承認 | `403` |
| `approve` の権限での承認 | `200` |
| 二重の決定 | `409` |
| 拒否 | `200` |
| 存在しない提案 | `404` |

**6項目すべて合格しました。** 隔離した Uvicorn は止まり、一時的な DB とファイルは消えました。本番のサービス（PID 729）は変わっていません。

# 第3章　トークンの寿命のテスト

## 3.1　承認の記録とトークン

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPROVAL SERVICE ====="
sed -n '1,260p' app/services/action_approval.py

echo
echo "===== 2. APPROVAL API ====="
sed -n '1,260p' app/api/approvals.py

echo
echo "===== 3. TOKEN ISSUE / REVOKE IMPLEMENTATION ====="
grep -nE '^(def |class |ALLOWED_SCOPES|TOKEN_ID_PATTERN)' app/services/api_tokens.py
sed -n '1,165p' app/services/api_tokens.py

echo
echo "===== 4. TOKEN CLI ARGUMENTS AND OUTPUT HANDLING ====="
sed -n '1,280p' app/cli/api_tokens.py

echo
echo "===== 5. AUDIT LOG REFERENCES ====="
grep -RInE 'audit_logs|action_approved|action_rejected|decided_by' \
  app --include='*.py' | head -160

echo
echo "===== 6. APPROVAL TEST COVERAGE ====="
grep -nE '^    def test_|^    async def test_' \
  tests/test_action_approval.py

echo
echo "APPROVAL_AUDIT_AND_TOKEN_REVIEW_COMPLETE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. API TOKEN TEST FILES ====="
find tests -maxdepth 1 -type f -name '*token*' -print

echo
echo "===== 2. TOKEN TEST CASES ====="
grep -nE '^    def test_|^    async def test_' tests/test_api_tokens.py 2>/dev/null || true

echo
echo "===== 3. TOKEN TEST IMPLEMENTATION ====="
if [ -f tests/test_api_tokens.py ]; then
    sed -n '1,340p' tests/test_api_tokens.py
fi

echo
echo "===== 4. TOKEN AUTH REFERENCES IN API TESTS ====="
grep -RInE 'verify_token|revok|expired|expires|approve|scope' \
    tests --include='test_*.py' | head -200

echo
echo "TOKEN_LIFECYCLE_TEST_REVIEW_COMPLETE"
```

承認の HTTP のテストは `verify_token` を模したものに差し替えているので、本物のトークンの DB を使った期限切れ・失効・権限の確認は保証されていませんでした。`tests/test_api_tokens.py` もありませんでした。

## 3.2　テストを足す

変えるのは、`app/cli/api_tokens.py`（ヘルプの表示に `approve` を足す）と、新しい `tests/test_api_tokens.py` の2つです。テストは一時的な SQLite を使い、実際の `verify_token()` で確かめます。本番の DB や発行済みのトークンにはアクセスしません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
from pathlib import Path

cli = Path("app/cli/api_tokens.py")
source = cli.read_text(encoding="utf-8")
old = 'help="Comma-separated scopes: read,analyze",'
new = 'help="Comma-separated scopes: read,analyze,approve",'

if source.count(old) != 1:
    raise SystemExit("CLI_HELP_TARGET_NOT_UNIQUE; no files changed")

cli.write_text(source.replace(old, new), encoding="utf-8")
print("CLI_HELP_UPDATED=YES")
PY

cat > tests/test_api_tokens.py <<'PY'
import json
import subprocess
import sys
import tempfile
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest.mock import patch

from app.services import api_tokens


class TestApiTokenLifecycle(unittest.TestCase):
    def setUp(self):
        self.temp_dir = tempfile.TemporaryDirectory(
            prefix="aidm-token-tests-"
        )
        self.db_path = Path(self.temp_dir.name) / "tokens.db"
        self.db_patch = patch.object(api_tokens, "DB_PATH", self.db_path)
        self.db_patch.start()
        api_tokens.initialize_api_token_store()

    def tearDown(self):
        self.db_patch.stop()
        self.temp_dir.cleanup()

    def issue(self, scopes=None, name="test-token", days=30):
        return api_tokens.issue_token(
            name,
            scopes if scopes is not None else {"approve"},
            days,
        )

    def test_valid_token_authenticates_with_its_scope(self):
        token_id, token = self.issue()
        self.assertTrue(api_tokens.verify_token(token, "approve"))
        self.assertEqual(len(token_id), 32)

    def test_missing_scope_is_rejected(self):
        _, token = self.issue({"read"})
        with self.assertRaises(PermissionError):
            api_tokens.verify_token(token, "approve")

    def test_expired_token_is_rejected(self):
        token_id, token = self.issue()
        expired = (
            datetime.now(timezone.utc) - timedelta(seconds=1)
        ).isoformat()

        with api_tokens._connect() as conn:
            conn.execute(
                "UPDATE api_tokens SET expires_at = ? WHERE token_id = ?",
                (expired, token_id),
            )

        self.assertFalse(api_tokens.verify_token(token, "approve"))

    def test_revoked_token_is_rejected(self):
        token_id, token = self.issue()
        self.assertTrue(api_tokens.revoke_token(token_id))
        self.assertFalse(api_tokens.verify_token(token, "approve"))

    def test_second_revocation_returns_no_change(self):
        token_id, _ = self.issue()
        self.assertTrue(api_tokens.revoke_token(token_id))
        self.assertFalse(api_tokens.revoke_token(token_id))

    def test_malformed_token_is_rejected(self):
        for token in (
            "",
            "not-a-token",
            "invalid-id.secret",
            ("g" * 32) + ".secret",
            ("a" * 32) + ".",
        ):
            with self.subTest(token_form=token[:12]):
                self.assertFalse(api_tokens.verify_token(token, "approve"))

    def test_wrong_secret_is_rejected(self):
        token_id, _ = self.issue()
        self.assertFalse(
            api_tokens.verify_token(token_id + ".wrong-secret", "approve")
        )

    def test_invalid_scope_cannot_be_issued(self):
        for scopes in (set(), {"root"}, {"approve", "admin"}):
            with self.subTest(scopes=scopes):
                with self.assertRaises(ValueError):
                    self.issue(scopes)

    def test_invalid_expiry_cannot_be_issued(self):
        for days in (0, -1, 366, True):
            with self.subTest(days=days):
                with self.assertRaises(ValueError):
                    self.issue(days=days)

    def test_token_listing_never_contains_plaintext_secret(self):
        token_id, token = self.issue()
        items = api_tokens.list_tokens()

        self.assertEqual(len(items), 1)
        self.assertEqual(items[0]["token_id"], token_id)
        self.assertEqual(items[0]["scopes"], ["approve"])
        self.assertNotIn(token, json.dumps(items))
        self.assertNotIn("secret_hash", items[0])

    def test_revoked_token_is_visible_as_revoked_without_secret(self):
        token_id, token = self.issue()
        api_tokens.revoke_token(token_id)

        item = api_tokens.list_tokens()[0]
        self.assertEqual(item["token_id"], token_id)
        self.assertIsNotNone(item["revoked_at"])
        self.assertNotIn(token, json.dumps(item))

    def test_cli_help_lists_approve_scope(self):
        result = subprocess.run(
            [
                sys.executable,
                "-m",
                "app.cli.api_tokens",
                "issue",
                "--help",
            ],
            cwd=Path.cwd(),
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("read,analyze,approve", result.stdout)


if __name__ == "__main__":
    unittest.main()
PY

echo
echo "===== TARGETED TOKEN TESTS ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    tests.test_api_tokens -v
TARGETED_EXIT=$?
echo "TARGETED_EXIT=$TARGETED_EXIT"

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$PWD" ./venv/bin/python -m unittest \
    discover -s tests -p 'test_*.py' -v
FULL_EXIT=$?
echo "FULL_TEST_EXIT=$FULL_EXIT"

echo
echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
    app/cli/api_tokens.py tests/test_api_tokens.py
sha256sum app/cli/api_tokens.py tests/test_api_tokens.py

echo
echo "===== SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts

echo
echo "TARGETED_EXIT=$TARGETED_EXIT"
echo "FULL_TEST_EXIT=$FULL_EXIT"
```

| 項目 | 結果 |
|---|---|
| 足したテスト | 12件 合格 |
| 全テスト | 104件 合格 |

確かめたのは、正しいトークンの認証、権限の不足・期限切れ・失効したトークン・形の誤り・秘密の値の不一致の拒否、権限・有効期限の誤った発行の拒否、二重の失効の安全、一覧に秘密の値が出ないこと、CLI のヘルプへの `approve` の追加です。

# 第4章　承認の理由を監査ログに残す

## 4.1　今の監査ログ

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPROVAL SERVICE ====="
sed -n '1,280p' app/services/action_approval.py

echo
echo "===== 2. APPROVAL API ====="
sed -n '1,300p' app/api/approvals.py

echo
echo "===== 3. AUDIT LOG SCHEMA AND WRITES ====="
grep -RInE 'CREATE TABLE.*audit_logs|audit_logs|target_type|target_id|occurred_at|action_approved|action_rejected' \
    app tests --include='*.py' | head -240

echo
echo "===== 4. APPROVAL TESTS ====="
sed -n '1,340p' tests/test_action_approval.py

echo
echo "===== 5. REQUEST REASON / COMMENT PATTERNS ====="
grep -RInE 'reason|comment|justification|description' \
    app/api app/schemas app/services --include='*.py' | head -180

echo
echo "APPROVAL_AUDIT_DESIGN_REVIEW_COMPLETE"
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUDIT LOG TABLE DEFINITION ====="
sed -n '1,115p' app/services/analysis_history.py

echo
echo "===== 2. DATABASE INITIALIZATION ====="
grep -n -A65 -B10 'def initialize_database' app/services/analysis_history.py

echo
echo "===== 3. EVENT SANITIZER ====="
sed -n '1,280p' app/services/event_sanitizer.py

echo
echo "===== 4. APPROVAL API AND SCHEMA CONVENTIONS ====="
grep -RInE 'BaseModel|Field\(.*max_length|model_validator|field_validator' \
    app/api app/schemas --include='*.py' | head -180

echo
echo "===== 5. MIGRATION MECHANISM ====="
find app -maxdepth 4 -type f \
    \( -iname '*migration*' -o -iname '*schema*' \) -print

echo
echo "AUDIT_REASON_COMPATIBILITY_REVIEW_COMPLETE"
```

今の監査ログに残るのは、日時・操作した人（トークンの ID）・操作の種類・対象の提案の ID だけで、承認・拒否の理由を保存する列がありませんでした。

## 4.2　設計

- `audit_logs.reason` を足す（NULL を許す）
- 既存の DB には `ALTER TABLE` で列を足すだけの移行を行い、既存の記録はそのまま残す
- 承認・拒否の API に、任意の `reason`（最大1,000文字）を足す
- 理由は既存の `sanitize_analysis_text()` で伏せ字にしてから保存する（Bearer トークン・秘密の情報・メールアドレス・IP アドレスなどが混ざるのを防ぐ）
- 理由を付けない今までの要求も受け付ける
- 状態の更新と理由の保存は、今と同じ1つのトランザクションで行う

変えるのは、`analysis_history.py`（移行）・`action_approval.py`（理由の伏せ字と保存）・`approvals.py`（理由の入力）・`tests/test_action_approval.py` の4つです。移行は一時的な SQLite で確かめます。

## 4.3　実装する

> **実行先：VM 230**

```bash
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
```

理由の保存と一時的な DB での移行のテストは合格しましたが、`app/api/approvals.py` の1か所で、改行の `\n` が本当の改行ではなく文字のままソースに書き込まれ、構文の誤りになりました。その箇所だけを直します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

/opt/ai-defense-manager/venv/bin/python3 - <<'PY'
from pathlib import Path

p = Path("app/api/approvals.py")
s = p.read_text(encoding="utf-8")

broken = r'''result = decide_action(\n            str(proposal_id), decision, actor,\n            request.reason if request is not None else None,\n        )'''
fixed = '''result = decide_action(
            str(proposal_id),
            decision,
            actor,
            request.reason if request is not None else None,
        )'''

if s.count(broken) != 1:
    raise SystemExit("Expected malformed block not found exactly once; no change made")

p.write_text(s.replace(broken, fixed), encoding="utf-8")
print("SYNTAX_BLOCK_FIXED=YES")
PY

echo
echo "===== SYNTAX CHECK ====="
/opt/ai-defense-manager/venv/bin/python3 -m py_compile \
    app/services/analysis_history.py \
    app/services/action_approval.py \
    app/api/approvals.py \
    tests/test_action_approval.py
echo "COMPILE_EXIT=$?"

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
echo "===== SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
    -p ActiveState -p SubState -p NRestarts

echo
echo "TARGETED_EXIT=$TARGETED_EXIT"
echo "FULL_TEST_EXIT=$FULL_EXIT"
```

| 項目 | 結果 |
|---|---|
| Python の構文の確認 | 合格 |
| 承認の機能のテスト | 24件 合格 |
| 全テスト | **111件 合格** |
| 古い DB のスキーマからの移行・移行のやり直し（何度でも同じ結果） | 合格 |
| 理由の伏せ字 | 合格 |

## 4.4　本番の DB を確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE PATH CONFIGURATION ====="
grep -nE '^[[:space:]]*DB_PATH[[:space:]]*=' app/services/analysis_history.py

DB_PATH=$(
  ./venv/bin/python -c \
  'from app.services.analysis_history import DB_PATH; print(DB_PATH)'
) || exit 1

echo
echo "===== 2. DATABASE FILE METADATA ====="
if [ -f "$DB_PATH" ]; then
  stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes MTIME=%y' "$DB_PATH"
else
  echo "DATABASE_FILE_NOT_FOUND"
fi

echo
echo "===== 3. RELATED SQLITE FILE METADATA ====="
for suffix in -wal -shm; do
  if [ -e "${DB_PATH}${suffix}" ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes MTIME=%y' "${DB_PATH}${suffix}"
  else
    echo "NOT_PRESENT: ${DB_PATH}${suffix}"
  fi
done

echo
echo "===== 4. EXISTING BACKUP FILES (METADATA ONLY) ====="
DB_DIR=$(dirname "$DB_PATH")
find "$DB_DIR" -maxdepth 2 -type f \
  \( -iname '*backup*' -o -iname '*.bak' -o -iname '*.sqlite*' \) \
  -printf '%p | %u:%g | %m | %s bytes | %TY-%Tm-%Td %TH:%TM:%TS\n' \
  2>/dev/null | head -50

echo
echo "===== 5. AUDIT TABLE SCHEMA ONLY ====="
if [ -f "$DB_PATH" ]; then
  DB_PATH="$DB_PATH" ./venv/bin/python - <<'PY'
import os
import sqlite3
from pathlib import Path

path = Path(os.environ["DB_PATH"])
uri = path.resolve().as_uri() + "?mode=ro"
conn = sqlite3.connect(uri, uri=True)
try:
    rows = conn.execute("PRAGMA table_info(audit_logs)").fetchall()
    if not rows:
        print("AUDIT_TABLE_NOT_FOUND")
    else:
        for row in rows:
            print(
                f"COLUMN={row[1]} TYPE={row[2]} "
                f"NOTNULL={row[3]} PRIMARY_KEY={row[5]}"
            )
finally:
    conn.close()
PY
fi

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
```

| 項目 | 結果 |
|---|---|
| DB | `/opt/ai-defense-manager/data/ai-defense.db`（`ai-defense:ai-defense`・`600`、90,112バイト） |
| WAL・SHM | 無し |
| 既存のバックアップ | 無し |
| `audit_logs.reason` | まだ無い |

## 4.5　移行の前にバックアップを取る

SQLite のオンラインのバックアップの機能で、整った写しを作ります。元の DB は読むだけで、止めたり再起動したりしません。

> **実行先：VM 230**

```bash
set -euo pipefail

SRC="/opt/ai-defense-manager/data/ai-defense.db"
BACKUP_DIR="/root/ai-defense-manager-backups"
DEST="${BACKUP_DIR}/ai-defense-pre-audit-reason-20261127.db"

echo "===== 1. BACKUP DESTINATION CHECK ====="
if [ ! -f "$SRC" ]; then
  echo "ERROR: source database not found"
  exit 1
fi
if [ -e "$DEST" ]; then
  echo "ERROR: backup destination already exists; refusing overwrite"
  exit 1
fi

install -d -o root -g root -m 0700 "$BACKUP_DIR"

echo
echo "===== 2. SQLITE ONLINE BACKUP ====="
SRC="$SRC" DEST="$DEST" python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

src = Path(os.environ["SRC"])
dest = Path(os.environ["DEST"])

source_uri = src.resolve().as_uri() + "?mode=ro"
source = sqlite3.connect(source_uri, uri=True)
target = None

try:
    # Create the destination exclusively; never overwrite an existing file.
    fd = os.open(dest, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    os.close(fd)
    target = sqlite3.connect(dest)
    source.backup(target)
    target.commit()

    result = target.execute("PRAGMA integrity_check").fetchone()
    if result != ("ok",):
        raise RuntimeError("Backup integrity check failed")
    print("SQLITE_BACKUP=SUCCESS")
    print("BACKUP_INTEGRITY_CHECK=PASS")
finally:
    if target is not None:
        target.close()
    source.close()
PY

chmod 0600 "$DEST"
chown root:root "$DEST"

echo
echo "===== 3. BACKUP METADATA ====="
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s bytes' "$DEST"
stat -c 'DIRECTORY=%n OWNER=%U:%G MODE=%a' "$BACKUP_DIR"

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
```

バックアップは `/root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db`（90,112バイト、`root:root`・`0600`、ディレクトリは `0700`）で、SQLite の整合性の確認も合格しました。

## 4.6　本番の DB に列を足す

実行する SQL は次の1文です。

```sql
ALTER TABLE audit_logs ADD COLUMN reason TEXT;
```

> **実行先：VM 230**

```bash
set -euo pipefail

DB="/opt/ai-defense-manager/data/ai-defense.db"
BACKUP="/root/ai-defense-manager-backups/ai-defense-pre-audit-reason-20261127.db"

echo "===== 1. BACKUP PRESENCE CHECK ====="
test -s "$BACKUP"
echo "BACKUP_PRESENT=YES"

echo
echo "===== 2. APPLY ADDITIVE MIGRATION ====="
DB="$DB" python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

db = Path(os.environ["DB"])
conn = sqlite3.connect(db, timeout=15)
try:
    conn.execute("BEGIN IMMEDIATE")
    columns = {
        row[1] for row in conn.execute("PRAGMA table_info(audit_logs)")
    }
    if "reason" not in columns:
        conn.execute("ALTER TABLE audit_logs ADD COLUMN reason TEXT")
        print("MIGRATION=APPLIED")
    else:
        print("MIGRATION=ALREADY_APPLIED")
    conn.commit()
except Exception:
    conn.rollback()
    raise
finally:
    conn.close()
PY

echo
echo "===== 3. VERIFY SCHEMA AND INTEGRITY ====="
DB="$DB" python3 - <<'PY'
import os
import sqlite3
from pathlib import Path

db = Path(os.environ["DB"])
conn = sqlite3.connect(db, timeout=15)
try:
    columns = conn.execute("PRAGMA table_info(audit_logs)").fetchall()
    reason = [row for row in columns if row[1] == "reason"]
    if len(reason) != 1 or reason[0][2].upper() != "TEXT" or reason[0][3] != 0:
        raise SystemExit("SCHEMA_CHECK=FAIL")
    print("REASON_COLUMN=present")
    print("REASON_TYPE=TEXT")
    print("REASON_NULLABLE=YES")

    integrity = conn.execute("PRAGMA integrity_check").fetchone()
    if integrity != ("ok",):
        raise SystemExit("INTEGRITY_CHECK=FAIL")
    print("INTEGRITY_CHECK=PASS")
finally:
    conn.close()
PY

echo
echo "===== 4. DATABASE METADATA ====="
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s bytes' "$DB"

echo
echo "===== 5. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p NRestarts
```

| 項目 | 結果 |
|---|---|
| バックアップがあること | 合格 |
| 移行 | 適用 |
| `reason` の列 | 有り（`TEXT`、NULL を許す） |
| SQLite の整合性の確認 | 合格 |
| DB の所有者・権限 | `ai-defense:ai-defense`・`600` |
| サービス | `active (running)`、再起動0回 |

既存の記録を変える SQL は実行していません。DB の大きさも 90,112バイトのままです。

# おわりに

第77部で、承認の API を隔離して確かめ、承認の理由を残せるようにしました。

| 項目 | 結果 |
|---|---|
| 動いている API | PID 729 は古いコードのまま（`/approve`・`/reject` は `404`） |
| 隔離した確認 | `127.0.0.1:18000`・一時的な DB で6項目すべて合格 |
| トークンの寿命のテスト | 12件 合格 |
| 承認の理由 | `audit_logs.reason` を足し、伏せ字にして保存。本番の DB に列を足した |
| テスト | 全111件 合格 |

次の第78部では、承認の API の結合テストを足し、承認した提案を実行するための土台（実行のゲートウェイ）を作ります。
