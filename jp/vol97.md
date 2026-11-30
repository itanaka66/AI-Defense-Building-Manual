---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第97部　シャドウの環境でレポートを HTTP で確かめる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第97部です。第96部で、本番から切り離したシャドウの環境（`127.0.0.1:8001`）を作りました。ここでは、シャドウの DB だけに検証用の API のトークンを発行し、5番目のエージェントのレポートが HTTP のレスポンスに入ることと、トークンの権限が分かれていることを確かめます。

| 項目 | 内容 |
|---|---|
| 検証用のトークン | 権限 `analyze` だけ、有効期間1日、シャドウの DB だけに発行 |
| 平文のトークン | 画面やログに出さず、`ai-defense` のユーザーだけが読めるファイルに保存 |
| 分析の履歴の保存 | テストでは模したものに置き換えて、DB に保存しない |

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
- トークンの ID は、本書には載せません。

# 第1章　トークンの作りを確かめる

> **実行先：VM 230**

```bash
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "===== API TOKEN IMPLEMENTATION ====="
sed -n '1,280p' "$SHADOW/app/services/api_tokens.py"

echo
echo "===== AUTHENTICATION IMPLEMENTATION ====="
sed -n '1,260p' "$SHADOW/app/core/api_auth.py"

echo
echo "===== TOKEN MANAGEMENT ROUTES ====="
grep -R -n -E \
  'create_api_token|issue_api_token|revoke_api_token|api.tokens|token' \
  "$SHADOW/app/api" "$SHADOW/app/cli" | head -100

echo
echo "===== TOKEN TEST HELPERS ====="
grep -R -n -E \
  'create_api_token|token_hash|Authorization.*Bearer|Bearer ' \
  /opt/ai-defense-manager/tests | head -100
```

検証用のトークンは `issue_token()` で発行でき、平文は DB に保存されず、ハッシュだけが保存されます。トークンは `token_id.secret` の形で、認証のときは `.` よりうしろの secret の部分だけを SHA-256 で照らし合わせます。

# 第2章　本番の DB に誤って登録したトークンを失効させる

> **注意：** 構築時、最初の検証用のトークンの発行は、シャドウの DB ではなく**本番の DB に登録されてしまいました**。発行のときの Python が、シャドウのコピーではなく本番のソースのモジュールを読み込み、本番の DB の `DB_PATH` を使ったためです。シャドウの API ではそのトークンが認証に通らず（シャドウの DB にそのトークンの ID の行が無い）、調べて分かりました。トークンを発行するときは、読み込んだモジュールと DB のパスがシャドウの環境のものであることを、発行の前に必ず確かめてください（次の章の手順は、そうしています）。

本番の DB に誤って登録されたトークンは、平文こそ公開していませんが、本番の API で認証に使えるおそれがあります。構築時は、承認を得てから、そのトークンの ID の1件だけを本番の DB で失効させました（2026-11-27 22:31:20 UTC。`REVOCATION_UPDATED: True`、失効のあとの認証は `False`）。ほかのトークン・DB の行・本番のサービスには触れていません。失効の手順はトークンの ID を含むため、本書には載せません。

# 第3章　シャドウの DB にトークンを発行し直す

発行の前に、Python が読み込むモジュールの場所と DB のパスがシャドウの環境であることを確かめ、違っていればその場で止めます。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  TOKEN_FILE="$TOKEN_FILE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

shadow = Path(os.environ["SHADOW"]).resolve()
os.chdir(shadow)

from app.services import analysis_history
from app.services import api_tokens

expected_db = shadow / "data" / "ai-defense-shadow.db"
actual_db = Path(analysis_history.DB_PATH).resolve()
module_path = Path(api_tokens.__file__).resolve()

print("TOKEN_MODULE:", module_path)
print("TOKEN_DATABASE:", actual_db)

if not module_path.is_relative_to(shadow):
    raise SystemExit("ABORT: token module is not from shadow directory")

if actual_db != expected_db:
    raise SystemExit("ABORT: token database is not the shadow database")

token_id, plaintext = api_tokens.issue_token(
    name="isolated-http-report-test",
    scopes={"analyze"},
    expires_in_days=1,
    actor="isolated-test",
)

token_path = Path(os.environ["TOKEN_FILE"])
token_path.write_text(plaintext, encoding="ascii")
token_path.chmod(0o600)

if token_path.stat().st_uid != os.getuid():
    raise SystemExit("ABORT: token file owner mismatch")

if not api_tokens.verify_token(plaintext, "analyze"):
    raise SystemExit("ABORT: newly issued token verification failed")

print("ISSUED_TOKEN_ID:", token_id)
print("TOKEN_SCOPE: analyze")
print("TOKEN_FILE_OWNER_UID:", token_path.stat().st_uid)
print("TOKEN_FILE_MODE:", oct(token_path.stat().st_mode & 0o777))
print("SHADOW_TOKEN_ISSUANCE: PASS")
PY
```

| 項目 | 結果 |
|---|---|
| 読み込んだモジュール | シャドウの側 |
| DB | `/var/tmp/ai-defense-manager-shadow/data/ai-defense-shadow.db` |
| 権限 | `analyze` だけ |
| トークンのファイル | UID 999（`ai-defense`）、`0600` |
| 発行の直後の認証 | 成功 |

# 第4章　HTTP でレポートを確かめる

## 4.1　レポートの HTTP のテスト

新しいトークンで、シャドウの API の分析のエンドポイントを確かめます。オーケストレーターは模したものにし、履歴の保存も止めます。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"
FIXTURE="$SHADOW/data/security_analysis_test_fixtures.py"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" TOKEN_FILE="$TOKEN_FILE" FIXTURE="$FIXTURE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib.util
import os
from pathlib import Path
from unittest.mock import AsyncMock, patch
from uuid import uuid4

os.chdir("/var/tmp/ai-defense-manager-shadow")

spec = importlib.util.spec_from_file_location(
    "security_analysis_test_fixtures", os.environ["FIXTURE"]
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

import app.main
from fastapi.testclient import TestClient

token = Path(os.environ["TOKEN_FILE"]).read_text(encoding="ascii").strip()
event = module.make_event()
request_id = uuid4()
result = module.make_result(event.event_id, request_id)

orchestrator = type(
    "MockOrchestrator", (),
    {"analyze": AsyncMock(return_value=result)},
)()

payload = {
    "request_id": str(request_id),
    "events": [event.model_dump(mode="json")],
    "analysis_context": "Isolated HTTP integration test",
    "requested_language": "ja",
}

with (
    TestClient(app.main.app) as client,
    patch("app.api.analysis.SecurityAnalysisOrchestrator",
          return_value=orchestrator),
    patch("app.api.analysis.save_analysis") as save,
):
    response = client.post(
        "/api/v1/analysis",
        headers={"Authorization": f"Bearer {token}"},
        json=payload,
    )

assert response.status_code == 200, response.text[:1000]
report = response.json().get("report")
assert isinstance(report, dict)
assert report["event_count"] == 1
assert report["severity"] == "high"
assert report["policy_allowed"] is True
assert report["summary"] == "HTTP integration security report"
assert orchestrator.analyze.await_count == 1
assert save.call_count == 1

print("HTTP_STATUS:", response.status_code)
print("REPORT_PRESENT: True")
print("REPORT_SERIALIZATION: PASS")
print("ORCHESTRATOR_CALL_COUNT:", orchestrator.analyze.await_count)
print("SAVE_INTERCEPTED_CALL_COUNT:", save.call_count)
print("DATABASE_PERSISTENCE_SUPPRESSED: True")
print("ISOLATED_HTTP_REPORT_TEST: PASS")
PY
```

| 確かめた項目 | 結果 |
|---|---|
| HTTP の状態 | 200 |
| レポート | あり（日本語、重大度 high、イベント1件、ポリシーは許可、`notify`） |
| JSON の変換 | 合格 |
| オーケストレーターの呼び出し | 1回 |
| 履歴の保存の関数の呼び出し | 1回（模したものなので、実際の DB には保存しない） |

## 4.2　トークンの権限の分離

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
TOKEN_FILE="$SHADOW/data/test-analyze-token.txt"

runuser -u ai-defense -- env \
  PYTHONPATH="$SHADOW" \
  SHADOW="$SHADOW" \
  TOKEN_FILE="$TOKEN_FILE" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
from pathlib import Path

os.chdir(os.environ["SHADOW"])

from app.services import analysis_history
from app.services import api_tokens

shadow = Path(os.environ["SHADOW"]).resolve()
expected_db = shadow / "data" / "ai-defense-shadow.db"

assert Path(api_tokens.__file__).resolve().is_relative_to(shadow)
assert Path(analysis_history.DB_PATH).resolve() == expected_db

token = Path(os.environ["TOKEN_FILE"]).read_text(
    encoding="ascii"
).strip()

print("DATABASE_IS_SHADOW:", True)

assert api_tokens.verify_token(token, "analyze") is True
print("ANALYZE_SCOPE: PASS")

for scope in ("read", "approve", "recovery"):
    try:
        result = api_tokens.verify_token(token, scope)
    except PermissionError:
        print(f"{scope.upper()}_SCOPE: DENIED_AS_EXPECTED")
    else:
        raise AssertionError(
            f"Unexpected permission result for {scope}: {result}"
        )

assert api_tokens.verify_token("invalid-token", "analyze") is False
print("INVALID_TOKEN_REJECTION: PASS")

assert api_tokens.verify_token(token, "unknown") is False
print("UNKNOWN_SCOPE_REJECTION: PASS")

print("TOKEN_SCOPE_ISOLATION: PASS")
PY
```

| 確かめた項目 | 結果 |
|---|---|
| analyze | 許可 |
| read・approve・recovery | 拒否 |
| 不正なトークン | 拒否 |
| 定義されていない権限 | 拒否 |
| DB の参照先 | シャドウの DB |

権限の昇格は起きませんでした。

## 4.3　シャドウの DB の監査の記録と整合

構築時は、シャドウの DB で、`integrity_check` が `ok`、検証用のトークンが失効していない `analyze` だけのもの、トークンの発行の監査ログが1件（`isolated-test`）、分析の履歴が4件のまま（HTTP のテストでは保存を止めたため）であることも確かめました。

> **実行先：VM 230**

```bash
set -e

SHADOW=/var/tmp/ai-defense-manager-shadow
DB="$SHADOW/data/ai-defense-shadow.db"

runuser -u ai-defense -- env DB="$DB" \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import os
import sqlite3

con = sqlite3.connect(f"file:{os.environ['DB']}?mode=ro", uri=True)
con.row_factory = sqlite3.Row

print("===== FOREIGN KEY CHECK =====")
violations = con.execute("PRAGMA foreign_key_check").fetchall()
print("FOREIGN_KEY_VIOLATIONS:", len(violations))
for row in violations[:20]:
    print(tuple(row))

print()
print("===== TABLE COUNTS =====")
tables = [
    "action_approvals",
    "action_proposals",
    "analysis_evidence",
    "analysis_runs",
    "api_tokens",
    "audit_logs",
    "dependency_monitor_history",
    "dependency_monitor_state",
    "execution_records",
    "notification_outbox",
]

for table in tables:
    count = con.execute(
        f'SELECT COUNT(*) FROM "{table}"'
    ).fetchone()[0]
    print(f"{table}: {count}")

print()
print("===== FOREIGN KEY DEFINITIONS =====")
for table in tables:
    refs = con.execute(
        f'PRAGMA foreign_key_list("{table}")'
    ).fetchall()
    for ref in refs:
        print(
            f"{table}.{ref['from']} -> "
            f"{ref['table']}.{ref['to']}"
        )

con.close()

if violations:
    raise SystemExit("FOREIGN_KEY_CHECK_FAILED")

print("SHADOW_DATABASE_REFERENTIAL_INTEGRITY: PASS")
PY
```

| 確かめた項目 | 結果 |
|---|---:|
| 外部キーの違反 | 0件 |
| analysis_runs | 4件 |
| analysis_evidence | 28件 |
| action_proposals | 4件 |
| action_approvals | 4件 |
| execution_records | 0件 |

# 第5章　本番に影響が無いことを確かめる

構築時は、本番の DB も読み取り専用で調べ、次のことを確かめました。

| 項目 | 本番 | シャドウ |
|---|---:|---:|
| `integrity_check` | ok | ok |
| 表の数 | 10 | 10 |
| 外部キーの違反 | 0 | 0 |
| analysis_runs | 4 | 4 |
| analysis_evidence | 28 | 28 |

本番の API のトークンの行は3件です。失効は削除ではないので、失効させた1件の行も残ります。本番の監査ログはシャドウより1件多く、これは第2章の失効の監査の記録です。

本番のトークンの棚卸しの結果は次のとおりです。

| トークン | 権限 | 状態 |
|---|---|---|
| ai-defense-client | analyze / read | 有効 |
| ai-defense-approval-operator | approve | 有効 |
| isolated-shadow-analysis-test（誤って登録したもの） | analyze | 失効済み |

既存の2つのトークンは有効なままで、本番のサービスは再起動していません。

# おわりに

第97部で、シャドウの環境で5番目のエージェントのレポートを HTTP で確かめました。

| 項目 | 結果 |
|---|---|
| 誤って本番に登録したトークン | 失効させた（ほかのトークンは有効のまま） |
| 検証用のトークン | シャドウの DB だけに発行し直した（`analyze`、1日） |
| HTTP のレポート | 200、レポートの JSON が入る |
| 権限の分離 | analyze だけ許可、ほかは拒否 |
| DB | シャドウ・本番とも整合、外部キーの違反なし |

次の第98部では、本物のオーケストレーターを通した HTTP のテストと、本番とシャドウのソースの差分の監査を行います。
