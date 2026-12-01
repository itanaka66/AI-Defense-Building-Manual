---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第81部　復旧の API と recovery の権限"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第81部です。第80部で、`recovery_required` になった実行を担当者が解決する処理を作りました。ここでは、それを API から使えるようにします。

| 決めたこと | 内容 |
|---|---|
| 権限 | 新しい `recovery` の権限。`approve` の権限では復旧できない |
| 担当者 | 要求の本文からは受け取らず、Authorization のヘッダーのトークンの ID を担当者にする |
| 入力 | 解決の結果（`succeeded`・`failed`・`cancelled`）・理由（1〜1,000文字）・外部の状態を確かめたことの確認（`true` だけ） |
| 防御の操作 | 復旧は、担当者が外部の状態を確かめたという申告を記録するだけで、ファイアウォールの操作や実際の防御の状態の確認はしない |

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　今の認証の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPROVAL API ROUTER ====="
sed -n '1,280p' app/api/approvals.py

echo
echo "===== 2. API TOKEN SCOPE DEFINITIONS ====="
grep -n -A35 -B12 -E 'ALLOWED_SCOPES|def .*scope|def issue|def verify' \
  app/services/api_tokens.py

echo
echo "===== 3. AUTHENTICATION DEPENDENCIES ====="
grep -R -n -A25 -B8 -E 'def require_scope|def verify_token|require_scope\\(' \
  app/core app/api

echo
echo "===== 4. ROUTER REGISTRATION ====="
grep -n -A12 -B8 'approvals\\|include_router' app/main.py

echo
echo "===== 5. APPROVAL HTTP TEST STRUCTURE ====="
grep -n -A35 -B8 -E '^class TestApprovalHTTP|scope|_actor|approve_http|reject_http' \
  tests/test_action_approval.py

echo
echo "===== 6. APPROVAL INTEGRATION TEST STRUCTURE ====="
sed -n '1,300p' tests/test_approval_integration.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUTH IMPLEMENTATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 2. MAIN ROUTER REGISTRATION ====="
sed -n '1,260p' app/main.py

echo
echo "===== 3. TOKEN SCOPE TESTS ====="
grep -n -A12 -B8 -E 'ALLOWED_SCOPES|approve|invalid_scope|scope' \
  tests/test_api_tokens.py

echo
echo "===== 4. APPROVAL INTEGRATION TEST IMPORTS AND SETUP ====="
sed -n '1,150p' tests/test_approval_integration.py

echo
echo "===== 5. EXECUTION RECOVERY SERVICE SIGNATURE ====="
grep -n -A100 '^def resolve_execution_recovery' \
  app/services/execution_gateway.py
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUTHENTICATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 2. TOKEN SCOPE DEFINITIONS ====="
grep -n -A25 -B10 'ALLOWED_SCOPES' app/services/api_tokens.py

echo
echo "===== 3. MAIN ROUTER REGISTRATION ====="
grep -n -A12 -B8 'include_router\|approvals' app/main.py

echo
echo "===== 4. APPROVAL ROUTER ====="
sed -n '1,240p' app/api/approvals.py

echo
echo "===== 5. APPROVAL HTTP TEST FIXTURES ====="
sed -n '1,260p' tests/test_action_approval.py

echo
echo "===== 6. TOKEN TEST FIXTURES ====="
sed -n '1,180p' tests/test_api_tokens.py

echo
echo "===== 7. RECOVERY SERVICE SIGNATURE ====="
grep -n -A100 '^def resolve_execution_recovery' app/services/execution_gateway.py
```

認証は `require_scope()` が受け持ち、トークンの ID を監査の担当者として使う作りです。

# 第2章　復旧の API を作る

## 2.1　実装する

ソースの4か所（`api_tokens.py` の権限・`main.py` の登録・CLI のヘルプ・新しい `app/api/recovery.py`）を変え、テストのファイル `tests/test_recovery_api.py` を1つ作ります。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY RECOVERY API IMPLEMENTATION ====="
python3 - <<'PY'
from pathlib import Path

root = Path("/opt/ai-defense-manager")

p = root / "app/services/api_tokens.py"
s = p.read_text()
old = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve"})'
new = 'ALLOWED_SCOPES = frozenset({"read", "analyze", "approve", "recovery"})'
if old not in s:
    raise SystemExit("TOKEN_SCOPE_SOURCE_MISMATCH")
p.write_text(s.replace(old, new, 1))

p = root / "app/main.py"
s = p.read_text()
old = "from app.api.approvals import router as approvals_router"
new = old + "\nfrom app.api.recovery import router as recovery_router"
if old not in s or "recovery_router" in s:
    raise SystemExit("MAIN_IMPORT_SOURCE_MISMATCH")
s = s.replace(old, new, 1)
old = "app.include_router(approvals_router)"
new = old + "\napp.include_router(recovery_router)"
if old not in s:
    raise SystemExit("MAIN_ROUTER_SOURCE_MISMATCH")
p.write_text(s.replace(old, new, 1))

api = '''import sqlite3
import re
from typing import Literal
from uuid import UUID

from fastapi import APIRouter, Depends, Header, HTTPException
from pydantic import BaseModel, Field, StrictBool, field_validator

from app.core.api_auth import require_scope
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
    resolve_execution_recovery_from_database,
)

router = APIRouter(prefix="/api/v1/recovery", tags=["Execution Recovery"])


class RecoveryResolutionRequest(BaseModel):
    resolution: Literal["succeeded", "failed", "cancelled"]
    reason: str = Field(min_length=1, max_length=1000)
    external_state_confirmed: StrictBool

    @field_validator("reason")
    @classmethod
    def validate_reason(cls, value):
        if not value.strip():
            raise ValueError("Reason must not be blank")
        if any(ord(char) < 32 and char not in "\\\\t" for char in value):
            raise ValueError("Reason contains control characters")
        return value


class RecoveryResolutionResponse(BaseModel):
    execution_id: UUID
    status: str
    recovery_actor: str
    completed_at: str


def _actor(authorization: str | None) -> str:
    if not authorization:
        raise HTTPException(status_code=401, detail="Bearer token required")

    scheme, separator, token = authorization.partition(" ")
    token_id, token_separator, _secret = token.partition(".")

    if (
        not separator
        or scheme.lower() != "bearer"
        or not token_separator
        or not token
        or token.strip() != token
        or not re.fullmatch(r"[0-9a-f]{32}", token_id)
        or not _secret
    ):
        raise HTTPException(
            status_code=401,
            detail="Invalid bearer authorization",
            headers={"WWW-Authenticate": "Bearer"},
        )

    return token_id


@router.post(
    "/{execution_id}/resolve",
    response_model=RecoveryResolutionResponse,
    dependencies=[Depends(require_scope("recovery"))],
)
async def resolve_recovery(
    execution_id: UUID,
    request: RecoveryResolutionRequest,
    authorization: str | None = Header(default=None, alias="Authorization"),
):
    actor = _actor(authorization)

    if request.external_state_confirmed is not True:
        raise HTTPException(
            status_code=422,
            detail="External state confirmation is required",
        )

    try:
        result = resolve_execution_recovery_from_database(
            str(execution_id),
            actor,
            request.resolution,
            request.reason,
            request.external_state_confirmed,
        )
    except ExecutionConflictError as exc:
        raise HTTPException(
            status_code=409,
            detail="Execution recovery state has changed",
        ) from exc
    except ExecutionIntegrityError as exc:
        message = str(exc)
        if message == "Execution record not found":
            raise HTTPException(
                status_code=404,
                detail="Execution record not found",
            ) from exc
        if message == "Recovery must be performed by a different operator":
            raise HTTPException(
                status_code=403,
                detail="Recovery requires a different operator",
            ) from exc
        raise HTTPException(
            status_code=500,
            detail="Recovery record integrity failure",
        ) from exc
    except ValueError as exc:
        raise HTTPException(
            status_code=422,
            detail="Invalid recovery request",
        ) from exc
    except (sqlite3.Error, OSError) as exc:
        raise HTTPException(
            status_code=503,
            detail="Recovery service unavailable",
        ) from exc

    return RecoveryResolutionResponse(**result)
'''
p = root / "app/api/recovery.py"
if p.exists():
    raise SystemExit("RECOVERY_API_ALREADY_EXISTS")
p.write_text(api)

p = root / "tests/test_api_tokens.py"
s = p.read_text()
old = 'self.assertIn("read,analyze,approve", result.stdout)'
new = 'self.assertIn("recovery", result.stdout)'
if old not in s:
    raise SystemExit("TOKEN_TEST_SOURCE_MISMATCH")
p.write_text(s.replace(old, new, 1))

test = '''import unittest
from unittest.mock import patch
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app
from app.services.execution_gateway import (
    ExecutionConflictError,
    ExecutionIntegrityError,
)


class TestRecoveryHTTP(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.client = TestClient(app)

    @classmethod
    def tearDownClass(cls):
        cls.client.close()

    def setUp(self):
        self.execution_id = str(uuid4())
        self.token_id = "b" * 32
        self.authorization = f"Bearer {self.token_id}.test-secret"
        self.payload = {
            "resolution": "failed",
            "reason": "Independent operator verified external state",
            "external_state_confirmed": True,
        }

    def post(self, authorization=None, include_auth=True, payload=None):
        headers = {}
        if include_auth:
            headers["Authorization"] = authorization or self.authorization
        return self.client.post(
            f"/api/v1/recovery/{self.execution_id}/resolve",
            headers=headers,
            json=self.payload if payload is None else payload,
        )

    def test_recovery_route_requires_authentication(self):
        response = self.post(include_auth=False)
        self.assertEqual(response.status_code, 401)
        self.assertIn("WWW-Authenticate", response.headers)

    def test_recovery_route_rejects_invalid_token(self):
        with patch("app.core.api_auth.verify_token", return_value=False):
            response = self.post()
        self.assertEqual(response.status_code, 401)

    def test_recovery_route_requires_independent_recovery_scope(self):
        with patch(
            "app.core.api_auth.verify_token",
            side_effect=PermissionError("insufficient scope"),
        ) as verify:
            response = self.post()
        self.assertEqual(response.status_code, 403)
        verify.assert_called_once_with(
            "b" * 32 + ".test-secret",
            "recovery",
        )

    def test_recovery_route_rejects_malformed_actor_token(self):
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(authorization="Bearer malformed-token")
        self.assertEqual(response.status_code, 401)

    def test_recovery_http_success_uses_authenticated_token_id_as_actor(self):
        result = {
            "execution_id": self.execution_id,
            "status": "failed",
            "recovery_actor": self.token_id,
            "completed_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                return_value=result,
            ) as resolve,
        ):
            response = self.post()

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.json()["recovery_actor"], self.token_id)
        resolve.assert_called_once_with(
            self.execution_id,
            self.token_id,
            "failed",
            self.payload["reason"],
            True,
        )

    def test_recovery_actor_cannot_be_supplied_in_request_body(self):
        payload = dict(self.payload)
        payload["recovery_actor"] = "c" * 32
        result = {
            "execution_id": self.execution_id,
            "status": "failed",
            "recovery_actor": self.token_id,
            "completed_at": "2026-11-27T03:00:00+00:00",
        }
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                return_value=result,
            ) as resolve,
        ):
            response = self.post(payload=payload)

        self.assertEqual(response.status_code, 200)
        self.assertEqual(resolve.call_args.args[1], self.token_id)

    def test_external_confirmation_must_be_true(self):
        payload = dict(self.payload)
        payload["external_state_confirmed"] = False
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_external_confirmation_rejects_string_coercion(self):
        payload = dict(self.payload)
        payload["external_state_confirmed"] = "true"
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_invalid_resolution_is_rejected(self):
        payload = dict(self.payload)
        payload["resolution"] = "pending"
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_blank_reason_is_rejected(self):
        payload = dict(self.payload)
        payload["reason"] = "   "
        with patch("app.core.api_auth.verify_token", return_value=True):
            response = self.post(payload=payload)
        self.assertEqual(response.status_code, 422)

    def test_execution_conflict_returns_409(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=ExecutionConflictError("conflict"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 409)

    def test_missing_execution_returns_404(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=ExecutionIntegrityError("Execution record not found"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 404)

    def test_same_operator_is_rejected(self):
        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=ExecutionIntegrityError(
                    "Recovery must be performed by a different operator"
                ),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 403)

    def test_database_unavailable_returns_503(self):
        import sqlite3

        with (
            patch("app.core.api_auth.verify_token", return_value=True),
            patch(
                "app.api.recovery.resolve_execution_recovery_from_database",
                side_effect=sqlite3.OperationalError("unavailable"),
            ),
        ):
            response = self.post()
        self.assertEqual(response.status_code, 503)


if __name__ == "__main__":
    unittest.main()
'''
p = root / "tests/test_recovery_api.py"
if p.exists():
    raise SystemExit("RECOVERY_API_TEST_ALREADY_EXISTS")
p.write_text(test)

print("SOURCE_CHANGES=APPLIED")
print("FILES=app/api/recovery.py,app/services/api_tokens.py,app/main.py,tests/test_api_tokens.py,tests/test_recovery_api.py")
PY
if [ $? -ne 0 ]; then
    echo "SOURCE_EDIT_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile \
  app/api/recovery.py \
  app/services/api_tokens.py \
  app/main.py \
  tests/test_api_tokens.py \
  tests/test_recovery_api.py || exit 1

echo
echo "===== 3. RECOVERY API TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_recovery_api -v || exit 1

echo
echo "===== 4. TOKEN SCOPE TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_api_tokens -v || exit 1

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
```

> **注意：** このスクリプトは、CLI のヘルプの文字列が古いままだったため、途中の確認（`TOKEN_SCOPE_SOURCE_MISMATCH`）で止まります。権限の追加・`main.py` の登録・`app/api/recovery.py`・テストのファイルは反映されているので、残りの CLI のヘルプだけを 2.2 で直します。

## 2.2　残りを反映して試す

変えるのは `app/cli/api_tokens.py` のヘルプの文字列だけです。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY CLI HELP UPDATE ====="
python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/api_tokens.py")
s = p.read_text()
old = 'help="Comma-separated scopes: read,analyze,approve"'
new = 'help="Comma-separated scopes: read,analyze,approve,recovery"'

count = s.count(old)
if count != 1:
    print(f"SOURCE_MISMATCH: expected exactly 1 occurrence, found {count}")
    raise SystemExit(1)

p.write_text(s.replace(old, new, 1))
print("CLI_HELP_UPDATED")
PY
if [ $? -ne 0 ]; then
    echo "SOURCE_EDIT_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile app/cli/api_tokens.py app/api/recovery.py app/services/api_tokens.py app/main.py
COMPILE_RC=$?
echo "COMPILE_EXIT=$COMPILE_RC"

echo
echo "===== 3. RECOVERY API TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_recovery_api -v
RECOVERY_RC=$?
echo "RECOVERY_TEST_EXIT=$RECOVERY_RC"

echo
echo "===== 4. TOKEN TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_api_tokens -v
TOKEN_RC=$?
echo "TOKEN_TEST_EXIT=$TOKEN_RC"

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_TEST_EXIT=$FULL_RC"

echo
echo "===== 6. FINAL SOURCE CHECK ====="
grep -n 'Comma-separated scopes' app/cli/api_tokens.py
stat -c 'FILE=%n OWNER=%U GROUP=%G MODE=%a SIZE=%s' app/cli/api_tokens.py

echo
echo "===== RESULT SUMMARY ====="
echo "COMPILE=$COMPILE_RC RECOVERY=$RECOVERY_RC TOKEN=$TOKEN_RC FULL=$FULL_RC"
```

復旧の API のテストは14件、トークンのテストは12件とも合格しましたが、全テストで既存の `test_approve_scope_is_registered` が失敗しました。このテストは、許される権限の集合を、`recovery` を足す前の集合とぴったり同じかで比べていました。承認の機能の不具合ではなく、テストの期待値が古いだけです。

## 2.3　テストの期待値を直す

変えるのは `tests/test_action_approval.py` の期待値だけです。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. INSPECT EXPECTED SCOPE SET ====="
sed -n '155,190p' tests/test_action_approval.py

echo
echo "===== 2. UPDATE TEST EXPECTATION ====="
python3 - <<'PY'
from pathlib import Path

p = Path("tests/test_action_approval.py")
s = p.read_text()

old = '{"read", "analyze", "approve"}'
new = '{"read", "analyze", "approve", "recovery"}'

count = s.count(old)
if count != 1:
    print(f"SOURCE_MISMATCH: expected 1 occurrence, found {count}")
    raise SystemExit(1)

p.write_text(s.replace(old, new, 1))
print("TEST_EXPECTATION_UPDATED")
PY
if [ $? -ne 0 ]; then
    echo "SOURCE_EDIT_FAILED"
    exit 1
fi

echo
echo "===== 3. TARGETED APPROVAL SCOPE TEST ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest \
  tests.test_action_approval.TestActionApproval.test_approve_scope_is_registered -v
TARGET_RC=$?
echo "TARGET_EXIT=$TARGET_RC"

echo
echo "===== 4. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_EXIT=$FULL_RC"

echo
echo "===== 5. RESULT ====="
echo "TARGET=$TARGET_RC FULL=$FULL_RC"
```

| 項目 | 結果 |
|---|---|
| 復旧の API のテスト | 14件 合格 |
| API トークンのテスト | 12件 合格 |
| 承認の権限の登録のテスト | 合格 |
| 全テスト | **190件 合格** |

# 第3章　本番で確かめる

## 3.1　本番の DB

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. PRODUCTION DATABASE FILE STATUS ====="
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' \
  /opt/ai-defense-manager/data/ai-defense.db

echo
echo "===== 2. EXECUTION RECORDS SCHEMA (READ ONLY) ====="
venv/bin/python - <<'PY'
import sqlite3

db = "/opt/ai-defense-manager/data/ai-defense.db"
conn = sqlite3.connect(f"file:{db}?mode=ro", uri=True)

try:
    row = conn.execute("""
        SELECT sql
        FROM sqlite_master
        WHERE type='table' AND name='execution_records'
    """).fetchone()

    if row is None:
        print("EXECUTION_RECORDS_TABLE=MISSING")
    else:
        print("EXECUTION_RECORDS_TABLE=EXISTS")
        print("TABLE_DDL:")
        print(row[0])

        print("COLUMNS:")
        for column in conn.execute("PRAGMA table_info(execution_records)"):
            print(
                f"name={column[1]} type={column[2]} "
                f"notnull={column[3]} default={column[4]} pk={column[5]}"
            )

    print("FOREIGN_KEY_DEFINITIONS:")
    for fk in conn.execute("PRAGMA foreign_key_list(execution_records)"):
        print(fk)

    print("INTEGRITY_CHECK:")
    print(conn.execute("PRAGMA integrity_check").fetchone()[0])
finally:
    conn.close()
PY

echo
echo "===== 3. SERVICE STATUS (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "===== 4. RESULT ====="
echo "READ_ONLY_INSPECTION_COMPLETE"
```

| 項目 | 結果 |
|---|---|
| `execution_records` | 有り。`recovery_required` を含む8つの状態を許す |
| 列 | 既存の10列のまま |
| `action_proposals` への外部キー | そのまま |
| SQLite の `integrity_check` | `ok` |

**本番の DB の状態の移行は、すでに反映されていました。** 新しく DB を変える必要はありません。

> **注意：** 構築の記録では、この時点で `ai-defense-manager.service` のプロセスが新しくなっていました（PID が `729` から `62629` に変わっていた）。サービスが起動するときの DB の初期化（第79部で組み込んだ移行）で、状態の移行が反映されたと考えられます。いつ・なぜ起動し直したかは記録にありません（不足情報メモ）。

## 3.2　動いているプロセスに復旧の API があるか

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. LIVE HEALTH ENDPOINT ====="
curl --silent --show-error --max-time 5 \
  -o /tmp/ai-defense-health-check.json \
  -w 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health
cat /tmp/ai-defense-health-check.json
rm -f /tmp/ai-defense-health-check.json

echo
echo "===== 2. LIVE OPENAPI RECOVERY ROUTE ====="
venv/bin/python - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

try:
    with urllib.request.urlopen(url, timeout=5) as response:
        print(f"HTTP_STATUS={response.status}")
        spec = json.load(response)

    paths = spec.get("paths", {})
    target = "/api/v1/recovery/{execution_id}/resolve"

    if target in paths:
        print("RECOVERY_ROUTE=PRESENT")
        print("METHODS=" + ",".join(sorted(paths[target].keys())))
        operation = paths[target].get("post", {})
        print("OPERATION_ID=" + str(operation.get("operationId")))
        print("SECURITY_SCHEMES=" + json.dumps(
            spec.get("components", {}).get("securitySchemes", {}),
            ensure_ascii=True,
        ))
    else:
        print("RECOVERY_ROUTE=ABSENT")

    for path in (
        "/api/v1/approvals/{proposal_id}/approve",
        "/api/v1/approvals/{proposal_id}/reject",
    ):
        print(f"{path}={'PRESENT' if path in paths else 'ABSENT'}")

except Exception as exc:
    print(f"LIVE_API_CHECK_FAILED={type(exc).__name__}: {exc}")
    raise SystemExit(1)
PY

echo
echo "===== 3. SERVICE PROCESS STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. FASTAPI APPLICATION CONFIGURATION ====="
grep -nE 'FastAPI\(|openapi_url|docs_url|redoc_url|recovery_router|include_router' \
  app/main.py

echo
echo "===== 2. RECOVERY ROUTER SOURCE ====="
sed -n '1,240p' app/api/recovery.py

echo
echo "===== 3. SYSTEMD EXECUTION CONFIGURATION ====="
systemctl show ai-defense-manager.service \
  -p ExecStart -p WorkingDirectory -p EnvironmentFiles \
  -p MainPID -p ActiveState -p SubState

echo
echo "===== 4. LIVE PROCESS COMMAND LINE ====="
PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"
if [ -n "$PID" ] && [ "$PID" != "0" ]; then
  tr '\0' ' ' < "/proc/$PID/cmdline"
  echo
else
  echo "NO_MAIN_PID"
fi

echo
echo "===== 5. SOURCE COMPILE CHECK ====="
venv/bin/python -m compileall -q app
echo "COMPILE_EXIT=$?"
```

`/openapi.json` の `404` は、OpenAPI を出さない設定（`openapi_url=None`）のためで、異常ではありません。ソースでは recovery のルーターの登録を確かめられました。そこで、OPTIONS で復旧の URL に問い合わせます。

> **実行先：VM 230**

```bash
echo "===== LIVE RECOVERY ROUTE PROBE ====="

curl --silent --show-error --max-time 5 \
  --request OPTIONS \
  --dump-header - \
  --output /dev/null \
  http://127.0.0.1:8000/api/v1/recovery/00000000-0000-0000-0000-000000000001/resolve

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

`405 Method Not Allowed`・`Allow: POST` が返りました。URL が存在し、POST を受け付けることを示しています。**動いているプロセスに、復旧の API が入っていることを確かめました。**

# おわりに

第81部で、復旧の API と `recovery` の権限を作りました。

| 項目 | 結果 |
|---|---|
| 復旧の API | `/api/v1/recovery/{id}/resolve`（POST、`recovery` の権限） |
| 担当者 | 認証したトークンの ID |
| テスト | 全190件 合格 |
| 本番の DB | 8つの状態の移行が反映済み |
| 動いているプロセス | 復旧の API を確認（PID 62629） |
| 復旧専用のトークン | まだ発行していない |

次の第82部では、トークンの発行・失効を監査ログに残すようにし、トークンの CLI のテストを足します。
