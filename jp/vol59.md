---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第59部　APIの認証を本番に入れる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第59部です。第57部・第58部で作って試した API のトークンによる認証を、本番に入れます。

1. 本番の SQLite に、トークンを管理するテーブルを作る
2. クライアント用のトークンを1つ発行し、ファイルと DB が合っていることを確かめる
3. サービスを再起動して、認証を有効にする
4. 本番で、認証の順番・Wazuh の取得の API の認証・ログに漏れないこと・最後に使った時刻の更新を確かめる

本番の試験では、AI の分析・履歴の保存・Wazuh や Ollama への通信が起きないように、入力の検証で必ず止まる要求を使います。

> **注意：** トークンの中身は、画面に出したり、貼り付けたり、ほかの人に渡したりしないでください。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　本番の DB にテーブルを作る

`api_tokens` のテーブルと、有効期限のインデックスだけを作ります。既存のテーブル・データは変えません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PRODUCTION API TOKEN SCHEMA INITIALIZATION ====="

./venv/bin/python - <<'PY'
import sqlite3

from app.services import api_tokens

db_path = api_tokens.DB_PATH
print("DATABASE_PATH=", db_path)

# 承認された初期化関数だけを実行
api_tokens.initialize_api_token_store()
print("SCHEMA_INITIALIZATION=COMPLETED")

# スキーマの存在確認のみ
with sqlite3.connect(db_path) as conn:
    conn.row_factory = sqlite3.Row

    table = conn.execute(
        """
        SELECT name, sql
        FROM sqlite_master
        WHERE type = 'table' AND name = 'api_tokens'
        """
    ).fetchone()

    index = conn.execute(
        """
        SELECT name, sql
        FROM sqlite_master
        WHERE type = 'index' AND name = 'idx_api_tokens_expires_at'
        """
    ).fetchone()

    columns = conn.execute(
        "PRAGMA table_info(api_tokens)"
    ).fetchall() if table else []

print("API_TOKENS_TABLE_EXISTS=", table is not None)
print("EXPIRY_INDEX_EXISTS=", index is not None)
print("COLUMN_NAMES=", ",".join(row["name"] for row in columns))

if not table or not index:
    raise SystemExit("SCHEMA_VERIFICATION=FAIL")

print("SCHEMA_VERIFICATION=PASS")
print("TOKEN_ISSUED=NO")
print("TOKEN_REVOKED=NO")
print("SERVICE_RESTARTED=NO")
print("LIVE_WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY
```

`api_tokens`（8つの列）と `idx_api_tokens_expires_at` ができ、`SCHEMA_VERIFICATION=PASS` でした。

# 第2章　トークンを発行する

## 2.1　CLI の引数と保存先

最小の権限の考え方で、用途に要るスコープだけを付けます。ここでは `read` と `analyze` の両方を付けました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN ISSUE ARGUMENT CHECK ====="

aidm-api-token issue --help

echo
echo "===== TOKEN STORAGE DIRECTORY CHECK ====="
namei -l /root
echo
echo "TOKEN_ISSUED=NO"
echo "DATABASE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

## 2.2　発行する

| 項目 | 値 |
|---|---|
| 名前 | `ai-defense-client` |
| スコープ | `read,analyze` |
| 有効期限 | 30日 |
| 保存先 | `/root/ai-defense-client.token`（`600`） |

> **実行先：VM 230**

```bash
echo "===== VM230: API CLIENT TOKEN ISSUE ====="

aidm-api-token issue \
  --name ai-defense-client \
  --scopes read,analyze \
  --expires-in-days 30 \
  --output /root/ai-defense-client.token

echo
echo "===== TOKEN FILE PERMISSION CHECK ====="
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s PATH=%n' /root/ai-defense-client.token

echo
echo "===== TOKEN VALUE DISPLAY ====="
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "TOKEN_VALUE_LOGGED=NO"
```

トークンのファイルは、所有者 `root`、`600`、77バイトでできました。トークンの中身は表示されていません。

## 2.3　発行したトークンを確かめる

発行の結果の表示が崩れていた（`TOKEN_ISSUED=YESE_LOGGED=NO"`）ので、発行し直さずに、DB の登録・スコープ・ハッシュの一致を読み取りだけで確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISSUED TOKEN READ-ONLY VERIFICATION ====="

./venv/bin/python - <<'PY'
import hashlib
import json
import os
import sqlite3
from pathlib import Path

token_id = "edcdfc1bfba5683c76c590fd41377ce7"
token_path = Path("/root/ai-defense-client.token")
db_path = "/opt/ai-defense-manager/data/ai-defense.db"

file_ok = False
db_ok = False
hash_ok = False

try:
    st = token_path.lstat()
    file_ok = (
        token_path.is_file()
        and not token_path.is_symlink()
        and st.st_uid == 0
        and (st.st_mode & 0o777) == 0o600
    )
    raw = token_path.read_text(encoding="ascii").strip()
    parts = raw.split(".", 1)
    format_ok = len(parts) == 2 and parts[0] == token_id
    if format_ok:
        secret_hash = hashlib.sha256(parts[1].encode("ascii")).hexdigest()
    else:
        secret_hash = ""
except Exception:
    format_ok = False
    secret_hash = ""

try:
    uri = "file:" + db_path + "?mode=ro"
    with sqlite3.connect(uri, uri=True) as conn:
        conn.row_factory = sqlite3.Row
        row = conn.execute(
            """
            SELECT token_id, secret_hash, name, scopes,
                   created_at, expires_at, revoked_at
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

    if row:
        db_ok = (
            row["name"] == "ai-defense-client"
            and row["revoked_at"] is None
        )
        hash_ok = (
            len(secret_hash) == 64
            and secret_hash == row["secret_hash"]
        )
        scopes = json.loads(row["scopes"])
        scopes_ok = (
            isinstance(scopes, list)
            and set(scopes) == {"read", "analyze"}
            and all(isinstance(x, str) for x in scopes)
        )
        expiry_ok = row["expires_at"] is not None
    else:
        scopes_ok = expiry_ok = False
except Exception:
    db_ok = hash_ok = scopes_ok = expiry_ok = False

print("TOKEN_FILE_OWNER_MODE_OK=", file_ok)
print("TOKEN_FILE_FORMAT_OK=", format_ok)
print("DATABASE_RECORD_EXISTS=", db_ok)
print("SECRET_HASH_MATCHES_FILE=", hash_ok)
print("SCOPES_READ_ANALYZE_ONLY=", scopes_ok)
print("EXPIRY_CONFIGURED=", expiry_ok)
print("TOKEN_VALUE_DISPLAYED=NO")
print("DATABASE_MODIFIED=NO")
print("TOKEN_REISSUED=NO")
print("SERVICE_RESTARTED=NO")

if all((file_ok, format_ok, db_ok, hash_ok, scopes_ok, expiry_ok)):
    print("TOKEN_VERIFICATION=PASS")
else:
    print("TOKEN_VERIFICATION=FAIL")
PY
```

| 確かめたこと | 結果 |
|---|---|
| ファイルの所有者・権限 | 合格（`root:root`・`600`） |
| トークンの形 | 合格 |
| SQLite への登録 | 合格 |
| ファイルと DB の SHA-256 の一致 | 合格 |
| スコープ | 合格（`read`・`analyze`） |
| 有効期限 | 合格 |
| トークンの値を出さない | 合格 |

# 第3章　サービスに反映する

## 3.1　再起動の前の点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PRE-RESTART FINAL AUDIT ====="

echo
echo "--- 1. Service runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group \
  -p ExecMainStartTimestamp \
  -p Restart \
  -p FragmentPath

echo
echo "--- 2. Service unit configuration ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 3. Listening socket ---"
ss -lntp | grep -E '127\.0\.0\.1:8000|0\.0\.0\.0:8000|\[::\]:8000' || true

echo
echo "--- 4. Source syntax check ---"
./venv/bin/python -m compileall -q app
echo "PYTHON_COMPILE=PASS"

echo
echo "--- 5. Authentication source presence ---"
grep -nE 'initialize_api_token_store|docs_url=None|redoc_url=None|openapi_url=None' app/main.py
grep -nE 'require_scope\("(read|analyze)"\)' app/api/analysis.py app/api/wazuh.py

echo
echo "--- 6. Token file metadata only ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' /root/ai-defense-client.token

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "SERVICE_RESTARTED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "PRODUCTION_DATABASE_MODIFIED=NO"
```

サービスは `active (running)`、`127.0.0.1:8000` だけで待ち受け、Python の構文は合格、3つの API のルートの認証は確かめ済み、OpenAPI・Swagger・ReDoc は無効、トークンのファイルは root 専用の `600` でした。

## 3.2　再起動

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED API SERVICE RESTART ====="

systemctl restart ai-defense-manager.service

echo
echo "===== SERVICE STATUS ====="
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p ExecMainStartTimestamp

echo
echo "===== LISTENING SOCKET ====="
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "===== LOCAL HEALTH CHECK ====="
curl --silent --show-error \
  --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

再起動の直後は、`127.0.0.1:8000` の待ち受けが見えず、`/health` は `HTTP_STATUS=000` でした。再起動はせずに状態を確かめます（ログの中のトークンのような文字列は伏せます）。

> **実行先：VM 230**

```bash
echo "===== VM230: API STARTUP FAILURE DIAGNOSTICS ====="

echo
echo "--- 1. systemd detailed state ---"
systemctl status ai-defense-manager.service --no-pager -l
systemctl show ai-defense-manager.service \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p NRestarts -p MainPID -p ExecStart

echo
echo "--- 2. Process state ---"
ps -o pid,ppid,user,group,stat,etime,comm -p 2203
echo
echo "--- 3. Listening sockets ---"
ss -lntp | grep -E '8000|uvicorn' || true

echo
echo "--- 4. Recent startup errors (sanitized) ---"
journalctl -u ai-defense-manager.service \
  --since "15 minutes ago" --no-pager -o cat |
python3 -c '
import re, sys
for line in sys.stdin:
    if re.search(r"error|exception|traceback|failed|denied|fatal|cannot|permission|import", line, re.I):
        line = re.sub(r"(?i)(bearer\s+)[A-Za-z0-9._~-]+", r"\1[REDACTED]", line)
        line = re.sub(r"(?i)(token[=: ]+)[A-Za-z0-9._~-]{12,}", r"\1[REDACTED]", line)
        print(line.rstrip()[:1000])
'

echo
echo "--- 5. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED_AGAIN=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 項目 | 結果 |
|---|---|
| systemd | `active (running)`（MainPID `2203`、再起動の回数 0） |
| Uvicorn・アプリケーションの起動 | 正常・complete |
| 待ち受け | `127.0.0.1:8000` |
| `/health` | `HTTP 200` |

先ほどの `000` は、起動の直後に確かめたためでした。

# 第4章　本番で認証を確かめる

## 4.1　分析の API の入力の形

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: LOCAL AUTHENTICATION TEST ====="

echo
echo "--- 1. Analysis endpoint input contract ---"
sed -n '1,120p' app/api/analysis.py

echo
echo "--- 2. Token file metadata ---"
stat -c 'OWNER=%U GROUP=%G MODE=%a SIZE=%s' /root/ai-defense-client.token

echo
echo "--- 3. Local health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "AUTH_TEST_REQUESTS=NOT_SENT"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "ANALYSIS_EXECUTION=NO"
```

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ANALYSIS REQUEST SCHEMA INSPECTION ====="

echo
echo "--- Request schema ---"
sed -n '1,240p' app/schemas/analysis.py

echo
echo "--- Related nested schemas ---"
grep -R -nE 'class AIAnalysisRequest|class .*Request|Field\(' app/schemas

echo
echo "SOURCE_MODIFIED=NO"
echo "AUTH_REQUESTS_SENT=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

分析の API は、認証のあとに `analyze_events()` を呼び、そのあと履歴を保存します。`events` は1件以上が必須なので、JSON としては正しく、`events` が空の `{"events":[]}` を送れば、入力の検証で必ず止まり、分析には進みません。

> **参考：** 正しくない JSON（`{` だけなど）を送ると、FastAPI が本文の解析のエラー（`422`）を認証より先に返すことがあり、認証の試験になりません。

## 4.2　認証の順番

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: AUTH ORDER TEST ====="

TOKEN="$(cat /root/ai-defense-client.token)"

echo
echo "--- 1. No token: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -X POST \
  -H 'Content-Type: application/json' \
  --data '{"events":[]}' \
  --output /dev/null \
  --write-out 'NO_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/analysis

echo
echo "--- 2. Valid token: expected 422 (schema rejection) ---"
curl --silent --show-error --max-time 5 \
  -X POST \
  -H "Authorization: Bearer ${TOKEN}" \
  -H 'Content-Type: application/json' \
  --data '{"events":[]}' \
  --output /dev/null \
  --write-out 'VALID_TOKEN_INVALID_SCHEMA_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/analysis

unset TOKEN

echo
echo "--- 3. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "ANALYSIS_EXECUTION=NO"
echo "PRODUCTION_HISTORY_WRITES=NO"
```

| 試験 | HTTP | 判定 |
|---|---:|---|
| トークンなし | 401 | 合格 |
| 正しいトークン＋正しくない入力 | 422 | 合格（認証を通ったあと、入力の検証で拒まれた） |
| `/health` | 200 | 合格 |

## 4.3　Wazuh の取得の API

本番の Wazuh へつながないように、認証の情報なし・正しくないトークンの要求だけを送ります。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: WAZUH EVENTS API AUTH GATE TEST ====="

echo
echo "--- 1. No token: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -X GET \
  --output /dev/null \
  --write-out 'NO_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- 2. Malformed Bearer: expected 401 ---"
curl --silent --show-error --max-time 5 \
  -H 'Authorization: Bearer invalid-test-token' \
  --output /dev/null \
  --write-out 'INVALID_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- 3. Health check ---"
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "VALID_TOKEN_USED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "DATABASE_MODIFIED=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
```

| 試験 | HTTP | 判定 |
|---|---:|---|
| トークンなし | 401 | 合格 |
| 正しくない Bearer のトークン | 401 | 合格 |
| `/health` | 200 | 合格 |

Wazuh への通信は起きていません。`403`（権限の不足）は第57部の独立した試験の結果を使い、本番の DB に試験用のトークンは足しません。

## 4.4　情報が漏れないか

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API AUTH SECURITY AUDIT ====="

echo
echo "--- 1. Authentication implementation ---"
sed -n '1,240p' app/core/api_auth.py

echo
echo "--- 2. Token verification and lifecycle ---"
grep -nE -B 5 -A 12 \
  'def verify_token|def revoke_token|def issue_token|last_used_at|expires_at|revoked_at|compare_digest|logger|print\(' \
  app/services/api_tokens.py

echo
echo "--- 3. Potential token logging ---"
grep -R -nE \
  'Authorization|Bearer|access_token|secret_hash|TOKEN_VALUE|logger\.(debug|info|warning|error|exception)|print\(' \
  app/core app/api app/services \
  --include='*.py' |
grep -v 'secret_hash = hashlib.sha256' |
head -100

echo
echo "--- 4. Exception response handling ---"
grep -R -nE \
  'exception_handler|HTTPException|traceback|debug=True|detail=|raise .* from' \
  app/main.py app/api \
  --include='*.py' |
head -120

echo
echo "--- 5. Service logging configuration ---"
systemctl show ai-defense-manager.service \
  -p StandardOutput -p StandardError -p LogLevelMax

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
echo "LIVE_WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 項目 | 判定 |
|---|---|
| Bearer のトークンをログに出さない | 合格（認証の処理に logger・print が無い） |
| SHA-256 の比較 | 合格（`hmac.compare_digest()`） |
| 期限切れ・失効の判定 | 合格 |
| スコープ不足 | 合格（`403`） |
| `last_used_at` | 合格（認証が成功したときだけ更新） |
| API の例外の応答 | 合格（決まったメッセージを返す） |

> **実行先：VM 230**

```bash
echo "===== VM230: AUTH FAILURE LOG LEAK TEST ====="

START_TIME="$(date --iso-8601=seconds)"

curl --silent --show-error --max-time 5 \
  -H 'Authorization: Bearer invalid-log-test-secret-000000000000' \
  --output /dev/null \
  --write-out 'INVALID_TOKEN_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/api/v1/wazuh/events

echo
echo "--- Recent journal: sensitive values redacted ---"
journalctl -u ai-defense-manager.service \
  --since "$START_TIME" --no-pager -o cat |
python3 -c '
import re, sys
for line in sys.stdin:
    line = re.sub(r"(?i)(bearer\s+)[A-Za-z0-9._~+/=-]+", r"\1[REDACTED]", line)
    line = re.sub(r"(?i)(token[=: ]+)[A-Za-z0-9._~+/=-]{12,}", r"\1[REDACTED]", line)
    print(line.rstrip()[:1000])
'

echo
echo "REAL_TOKEN_USED=NO"
echo "DATABASE_MODIFIED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

正しくないトークンで `401` になり、journal には接続元・パス・ステータスだけが記録され、トークンの値は出ていませんでした。

## 4.5　最後に使った時刻

本番のトークンを画面や引数に出さずに、認証のついた POST を1回だけ送ります。`events: []` で `422` になるので、分析・履歴の保存・Wazuh への接続は起きません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: LAST_USED_AT PRODUCTION VERIFICATION ====="

./venv/bin/python - <<'PY'
import sqlite3
from pathlib import Path
import httpx

TOKEN_PATH = Path("/root/ai-defense-client.token")
DB_PATH = "/opt/ai-defense-manager/data/ai-defense.db"
TOKEN_ID = "edcdfc1bfba5683c76c590fd41377ce7"

def read_last_used():
    uri = "file:" + DB_PATH + "?mode=ro"
    with sqlite3.connect(uri, uri=True) as conn:
        row = conn.execute(
            "SELECT last_used_at FROM api_tokens WHERE token_id = ?",
            (TOKEN_ID,),
        ).fetchone()
    if row is None:
        raise RuntimeError("Token record not found")
    return row[0]

before = read_last_used()
token = TOKEN_PATH.read_text(encoding="ascii").strip()

response = httpx.post(
    "http://127.0.0.1:8000/api/v1/analysis",
    headers={"Authorization": f"Bearer {token}"},
    json={"events": []},
    timeout=5.0,
)

after = read_last_used()

print("HTTP_STATUS=", response.status_code)
print("LAST_USED_BEFORE_SET=", before is not None)
print("LAST_USED_AFTER_SET=", after is not None)
print("LAST_USED_CHANGED=", before != after)
print("TOKEN_VALUE_DISPLAYED=NO")

if response.status_code == 422 and after is not None and before != after:
    print("LAST_USED_AT_VERIFICATION=PASS")
else:
    print("LAST_USED_AT_VERIFICATION=FAIL")

print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
print("ANALYSIS_EXECUTION=NO")
print("HISTORY_WRITES=NO")
PY
```

認証が成功したときに、本番の SQLite の `last_used_at` が更新されたことを確かめました。

# おわりに

第59部で、API のトークンによる認証を本番に入れました。

| 項目 | 結果 |
|---|---|
| 本番の DB | `api_tokens` と期限のインデックスを作った |
| トークン | `ai-defense-client`（`read,analyze`、30日）を発行。`/root/ai-defense-client.token`（`600`） |
| サービス | 再起動し、認証が有効（`/health` は認証なし） |
| 本番の試験 | トークンなし・正しくないトークンは `401`、正しいトークンは認証を通る、ログにトークンは出ない、`last_used_at` が更新される |
| ドキュメント | `/docs`・`/redoc`・`/openapi.json` は無効 |

> **運用の注意：** トークンの有効期限は30日です。期限の前に `aidm-api-token` で新しいトークンを発行し、古いものを `revoke` で失効させます（運用マニュアル）。

次の第60部では、API のエラーの応答とログから情報が漏れないかを点検します。
