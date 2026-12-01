---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第60部　エラーの応答とログから情報が漏れないようにする"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第60部です。第59部で、API の認証を本番に入れました。ここでは、API のエラーの応答とログから、内部の情報や入力された値が漏れないかを点検します。

1. API のエラーの応答の作りを読み、処理されない例外で内部の情報が出ないかを試す
2. 入力の検証のエラー（`422`）の応答に、送られた値がそのまま入ることを見つけ、決まったメッセージに直す
3. Uvicorn のログ・journal・syslog の保存先と権限を点検する

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　エラーの応答を点検する

## 1.1　エラーの応答の作り

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API ERROR DISCLOSURE STATIC AUDIT ====="

echo
echo "--- 1. API exception handlers ---"
grep -RInE \
  'except |HTTPException|detail=|raise .*Exception|str\(e\)|repr\(e\)|traceback|logger\.(exception|error)' \
  app/api app/core/api_auth.py app/main.py \
  --include='*.py' |
grep -v '__pycache__' |
head -160

echo
echo "--- 2. Response and middleware configuration ---"
grep -RInE \
  'exception_handler|RequestValidationError|add_middleware|CORSMiddleware|TrustedHostMiddleware|debug=' \
  app \
  --include='*.py' |
grep -v '__pycache__' |
head -120

echo
echo "--- 3. Production service debug settings ---"
systemctl show ai-defense-manager.service \
  -p Environment -p EnvironmentFiles -p ExecStart \
  --no-pager |
sed -E 's/(TOKEN|SECRET|PASSWORD|KEY)=([^ ]+)/\1=[REDACTED]/Ig'

echo
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

| 対象 | 結果 |
|---|---|
| 分析の API・Wazuh の API | 決まった文字列でエラーを返す |
| 認証 | 決まった文字列で `401`・`403`・`503` |
| 例外の文字列をそのまま返す | 無い |
| traceback を出す | 無い |
| Uvicorn の debug | 起動の引数に無い |

## 1.2　ミドルウェアと全体の例外の処理

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: MIDDLEWARE AND GLOBAL ERROR HANDLER AUDIT ====="

echo
echo "--- 1. app/main.py lines 1-150 ---"
nl -ba app/main.py | sed -n '1,150p'

echo
echo "--- 2. Middleware and exception registrations ---"
grep -RInE \
  'add_middleware|@app\.exception_handler|exception_handler\(|ExceptionMiddleware|ServerErrorMiddleware|CORSMiddleware|allow_origins|allow_credentials|allow_methods|allow_headers' \
  app \
  --include='*.py' |
grep -v '__pycache__' |
head -120

echo
echo "--- 3. Debug and reload references ---"
grep -RInE \
  'debug[[:space:]]*=|--reload|reload[[:space:]]*=' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null |
head -80

echo
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

本文の上限（256KiB、超えたら決まった JSON で `413`）、OpenAPI などの無効化はありましたが、アプリケーション独自の全体の例外の処理や CORS のミドルウェアはありませんでした。

## 1.3　処理されない例外を試す

本番には影響しない、独立したアプリケーションで試します。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED UNHANDLED EXCEPTION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

app = FastAPI(debug=False)

@app.get("/test-error")
async def test_error():
    raise RuntimeError("INTERNAL_SECRET_MARKER_DO_NOT_DISCLOSE")

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "GET",
    "scheme": "http",
    "path": "/test-error",
    "raw_path": b"/test-error",
    "query_string": b"",
    "root_path": "",
    "headers": [],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

async def receive():
    return {"type": "http.request", "body": b"", "more_body": False}

async def send(message):
    messages.append(message)

try:
    awaitable = wrapped(scope, receive, send)
    asyncio.run(awaitable)
except RuntimeError:
    pass

start = next(m for m in messages if m["type"] == "http.response.start")
body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)

text = body.decode("utf-8", errors="replace")
print("HTTP_STATUS=", start["status"])
print("RESPONSE_IS_JSON=", bool(text) and text.lstrip().startswith("{"))
print("INTERNAL_MARKER_IN_RESPONSE=", "INTERNAL_SECRET_MARKER" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("GENERIC_500_RESPONSE=", start["status"] == 500 and "Internal Server Error" in text)
PY

echo
echo "PRODUCTION_SERVICE_TOUCHED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

処理されない例外のときは `HTTP 500`・`Internal Server Error` だけで、内部の例外の印や traceback は含まれませんでした（FastAPI の `debug=False`）。

## 1.4　入力の検証のエラーを試す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED VALIDATION ERROR DISCLOSURE TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI
from pydantic import BaseModel, ConfigDict, Field
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

class RequestModel(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

app = FastAPI(debug=False)

@app.post("/test-validation")
async def test_validation(payload: RequestModel):
    return {"accepted": True}

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

body = json.dumps({
    "events": [],
    "internal_probe": "VALIDATION_SECRET_MARKER"
}).encode()

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "POST",
    "scheme": "http",
    "path": "/test-validation",
    "raw_path": b"/test-validation",
    "query_string": b"",
    "root_path": "",
    "headers": [
        (b"content-type", b"application/json"),
        (b"content-length", str(len(body)).encode()),
    ],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

sent = False

async def receive():
    global sent
    if not sent:
        sent = True
        return {"type": "http.request", "body": body, "more_body": False}
    return {"type": "http.disconnect"}

async def send(message):
    messages.append(message)

asyncio.run(wrapped(scope, receive, send))

start = next(m for m in messages if m["type"] == "http.response.start")
response_body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)
text = response_body.decode("utf-8", errors="replace")

try:
    parsed = json.loads(text)
except json.JSONDecodeError:
    parsed = {}

print("HTTP_STATUS=", start["status"])
print("JSON_RESPONSE=", isinstance(parsed, dict))
print("VALIDATION_DETAIL_PRESENT=", "detail" in parsed)
print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
print("EXTRA_INPUT_VALUE_IN_RESPONSE=", "internal_probe" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("VALIDATION_DISCLOSURE_TEST=", "PASS" if (
    start["status"] == 422
    and "VALIDATION_SECRET_MARKER" not in text
    and "Traceback" not in text
) else "FAIL")
PY

echo
echo "PRODUCTION_SERVICE_TOUCHED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

**問題が見つかりました。** FastAPI・Pydantic の標準の `422` の応答には、送られた本文の一部（入力した値・余分な項目の値）が含まれていました。秘密の情報を間違って送ると、それが応答に返ることになります（独立した試験で見つけたもので、本番で漏れたわけではありません）。

# 第2章　`422` の応答を決まったメッセージにする

## 2.1　影響を確かめる

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: VALIDATION ERROR CLIENT COMPATIBILITY AUDIT ====="

echo
echo "--- 1. FastAPI / Pydantic versions ---"
./venv/bin/python - <<'PY'
import fastapi
import pydantic
print("FASTAPI_VERSION=", fastapi.__version__)
print("PYDANTIC_VERSION=", pydantic.__version__)
PY

echo
echo "--- 2. Validation error response references ---"
grep -RInE \
  'RequestValidationError|422|Unprocessable Entity|response\.json\(\).*detail|detail.*response|loc.*msg.*type' \
  app tests 2>/dev/null |
head -160

echo
echo "--- 3. API request models ---"
grep -RInE \
  '^class .*Request|^class .*Model|model_config|Field\(' \
  app/api app/models \
  --include='*.py' 2>/dev/null |
head -160

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

FastAPI 0.165.0・Pydantic 2.14.4 で、アプリケーションの中に `422` の詳しい内容を使うクライアントの処理はありませんでした。ほかのエラーの応答も決まったメッセージなので、`422` も次の形にそろえます。

```json
{
  "detail": "Invalid request"
}
```

## 2.2　直し方を独立した環境で試す

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED VALIDATION SANITIZER TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict, Field
from starlette.middleware.exceptions import ExceptionMiddleware
from starlette.middleware.errors import ServerErrorMiddleware

class RequestModel(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

app = FastAPI(debug=False)

@app.exception_handler(RequestValidationError)
async def sanitized_validation_error(
    request: Request,
    exc: RequestValidationError,
):
    return JSONResponse(
        status_code=422,
        content={"detail": "Invalid request"},
    )

@app.post("/test-validation")
async def test_validation(payload: RequestModel):
    return {"accepted": True}

wrapped = ServerErrorMiddleware(
    ExceptionMiddleware(app, handlers=app.exception_handlers, debug=False),
    debug=False,
)

body = json.dumps({
    "events": [],
    "internal_probe": "VALIDATION_SECRET_MARKER"
}).encode()

messages = []
scope = {
    "type": "http",
    "asgi": {"version": "3.0", "spec_version": "2.3"},
    "http_version": "1.1",
    "method": "POST",
    "scheme": "http",
    "path": "/test-validation",
    "raw_path": b"/test-validation",
    "query_string": b"",
    "root_path": "",
    "headers": [
        (b"content-type", b"application/json"),
        (b"content-length", str(len(body)).encode()),
    ],
    "client": ("127.0.0.1", 12345),
    "server": ("127.0.0.1", 8000),
}

sent = False

async def receive():
    global sent
    if not sent:
        sent = True
        return {"type": "http.request", "body": body, "more_body": False}
    return {"type": "http.disconnect"}

async def send(message):
    messages.append(message)

asyncio.run(wrapped(scope, receive, send))

start = next(m for m in messages if m["type"] == "http.response.start")
response_body = b"".join(
    m.get("body", b"")
    for m in messages
    if m["type"] == "http.response.body"
)
text = response_body.decode("utf-8", errors="replace")

try:
    parsed = json.loads(text)
except json.JSONDecodeError:
    parsed = {}

print("HTTP_STATUS=", start["status"])
print("RESPONSE=", json.dumps(parsed, ensure_ascii=False))
print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
print("EXTRA_INPUT_VALUE_IN_RESPONSE=", "internal_probe" in text)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)
print("SANITIZER_TEST=", "PASS" if (
    start["status"] == 422
    and parsed == {"detail": "Invalid request"}
    and "VALIDATION_SECRET_MARKER" not in text
    and "internal_probe" not in text
    and "Traceback" not in text
) else "FAIL")
PY

echo
echo "PRODUCTION_SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

`422` のまま、応答は `{"detail":"Invalid request"}` だけになり、入力の値・余分な項目の値・traceback は出なくなりました。

## 2.3　変える前の確認

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: VALIDATION SANITIZER PRE-PATCH AUDIT ====="

echo
echo "--- Current source metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py

echo
echo "--- Current source SHA256 ---"
sha256sum app/main.py

echo
echo "--- Existing approved backup ---"
if [ -f /var/backups/ai-defense-manager/api-auth-20261124/app-main.py ]; then
  stat -c 'BACKUP_OWNER=%U:%G MODE=%a SIZE=%s' \
    /var/backups/ai-defense-manager/api-auth-20261124/app-main.py
  sha256sum /var/backups/ai-defense-manager/api-auth-20261124/app-main.py
else
  echo "EXISTING_BACKUP_NOT_FOUND"
fi

echo
echo "--- Existing imports and app construction ---"
sed -n '1,12p' app/main.py
sed -n '82,125p' app/main.py

echo
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

```bash
echo "===== VM230: EXISTING SOURCE BACKUP INSPECTION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/api-auth-20261124"

echo
echo "--- Backup directory ---"
ls -lah "$BACKUP_DIR"

echo
echo "--- Archive contents matching app/main.py ---"
find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.tar*' -print0 |
while IFS= read -r -d '' archive; do
  echo "ARCHIVE=$archive"
  tar -tf "$archive" | grep -E '(^|/)app/main\.py$' || true
done

echo
echo "--- Current source metadata ---"
stat -c '%U:%G %a %s %n' /opt/ai-defense-manager/app/main.py

echo
echo "SOURCE_MODIFIED=NO"
echo "BACKUP_CREATED=NO"
echo "SERVICE_RESTARTED=NO"
```

```bash
echo "===== VM230: BACKUP INTEGRITY VERIFICATION ====="

cd /var/backups/ai-defense-manager/api-auth-20261124

echo
echo "--- Backup archive checksum ---"
sha256sum -c SHA256SUMS

echo
echo "--- Archived app/main.py checksum ---"
tar -xOzf application-source.tar.gz app/main.py | sha256sum

echo
echo "--- Current app/main.py checksum ---"
sha256sum /opt/ai-defense-manager/app/main.py

echo
echo "BACKUP_MODIFIED=NO"
echo "SOURCE_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

既存の控え（`application-source.tar.gz`）の整合性は合格でしたが、中の `app/main.py` は API の認証を入れる前のもので、いまのものとハッシュが違います。**この控えで、いまのソースを上書きしてはいけません。**

## 2.4　`app/main.py` を直す

`app/main.py` だけを変え、構文を確かめます。サービスの再起動・本番の API への要求・DB の変更はしません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: APPLY VALIDATION ERROR SANITIZER ====="

./venv/bin/python - <<'PY'
from pathlib import Path
import os
import stat
import tempfile

path = Path("/opt/ai-defense-manager/app/main.py")
original = path.read_text(encoding="utf-8")
before_stat = path.stat()

if "RequestValidationError" in original or "Invalid request" in original:
    raise SystemExit("ABORT: validation handler may already exist")

old_import = "from fastapi import FastAPI\n"
new_import = (
    "from fastapi import FastAPI, Request\n"
    "from fastapi.exceptions import RequestValidationError\n"
    "from fastapi.responses import JSONResponse\n"
)

if original.count(old_import) != 1:
    raise SystemExit("ABORT: unexpected FastAPI import layout")

updated = original.replace(old_import, new_import, 1)

anchor = "app.add_middleware(\n"
handler = (
    "@app.exception_handler(RequestValidationError)\n"
    "async def sanitized_validation_error(\n"
    "    request: Request,\n"
    "    exc: RequestValidationError,\n"
    "):\n"
    '    return JSONResponse(status_code=422, content={"detail": "Invalid request"})\n'
    "\n\n"
)

if updated.count(anchor) != 1:
    raise SystemExit("ABORT: middleware insertion point is not unique")

updated = updated.replace(anchor, handler + anchor, 1)

fd, temp_name = tempfile.mkstemp(
    prefix=".main.py.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())

    os.chown(temp_name, before_stat.st_uid, before_stat.st_gid)
    os.chmod(temp_name, stat.S_IMODE(before_stat.st_mode))
    os.replace(temp_name, path)

    dir_fd = os.open(path.parent, os.O_RDONLY | getattr(os, "O_DIRECTORY", 0))
    try:
        os.fsync(dir_fd)
    finally:
        os.close(dir_fd)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("SOURCE_PATCHED=YES")
print("OWNER_AND_MODE_PRESERVED=YES")
PY

echo
echo "--- Python syntax check ---"
./venv/bin/python -m py_compile app/main.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Patch diff ---"
diff -u <(git show HEAD:app/main.py 2>/dev/null || true) app/main.py | head -100

echo
echo "--- Current source metadata and hash ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py
sha256sum app/main.py

echo
echo "SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "PRODUCTION_API_REQUESTS=NO"
```

> **注意：** 構築の記録では、このとき新しい控えは作っていません。自分の環境で行うときは、直す前に `app/main.py` を控えておくと安全です。

構文の検査は合格し、所有者・権限もそのままでした（スクリプトの中の `diff` は比べる元が無く、ファイル全体が足されたように表示されます）。

## 2.5　直したアプリケーションで試す

直した `app.main.app` を読み込み、独立した要求で確かめます。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PATCHED APPLICATION VALIDATION TEST ====="

./venv/bin/python - <<'PY'
import asyncio
import json
import httpx
from pydantic import BaseModel, ConfigDict, Field
from app.main import app

class ProbeRequest(BaseModel):
    model_config = ConfigDict(extra="forbid")
    events: list[str] = Field(min_length=1, max_length=100)

async def temporary_probe(payload: ProbeRequest):
    return {"accepted": True}

app.add_api_route(
    "/__isolated_validation_probe",
    temporary_probe,
    methods=["POST"],
)

async def main():
    transport = httpx.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx.AsyncClient(
        transport=transport,
        base_url="http://isolated.test",
    ) as client:
        response = await client.post(
            "/__isolated_validation_probe",
            json={
                "events": [],
                "internal_probe": "VALIDATION_SECRET_MARKER",
            },
        )

    text = response.text
    try:
        data = response.json()
    except ValueError:
        data = None

    print("HTTP_STATUS=", response.status_code)
    print("RESPONSE=", json.dumps(data, ensure_ascii=False))
    print("SECRET_MARKER_IN_RESPONSE=", "VALIDATION_SECRET_MARKER" in text)
    print("EXTRA_FIELD_IN_RESPONSE=", "internal_probe" in text)
    print("TRACEBACK_IN_RESPONSE=", "Traceback" in text)

    passed = (
        response.status_code == 422
        and data == {"detail": "Invalid request"}
        and "VALIDATION_SECRET_MARKER" not in text
        and "internal_probe" not in text
        and "Traceback" not in text
    )
    print("PATCHED_APPLICATION_TEST=", "PASS" if passed else "FAIL")

asyncio.run(main())
PY

echo
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "EXTERNAL_NETWORK_REQUESTS=NO"
```

`422`・決まった応答・秘密の印や余分な項目や traceback を出さない、がすべて合格でした。

## 2.6　最後のソースの点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: FINAL SANITIZER SOURCE AUDIT ====="

echo
echo "--- 1. New handler and imports ---"
grep -n -A12 -B4 \
  'RequestValidationError\|sanitized_validation_error' \
  app/main.py

echo
echo "--- 2. Route and middleware declarations ---"
grep -nE \
  'add_middleware|include_router|@app\.get|@app\.exception_handler|docs_url|redoc_url|openapi_url|lifespan=' \
  app/main.py

echo
echo "--- 3. Authentication dependencies remain present ---"
grep -nE \
  'require_scope|Depends\(require_scope' \
  app/api/analysis.py app/api/wazuh.py

echo
echo "--- 4. Syntax and unit verification ---"
./venv/bin/python -m compileall -q app
echo "COMPILEALL=PASS"

systemd-analyze verify /etc/systemd/system/ai-defense-manager.service
echo "SYSTEMD_UNIT_VERIFY=PASS"

echo
echo "--- 5. Source metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py
sha256sum app/main.py

echo
echo "PRODUCTION_SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

決まった `422` の応答の処理、API の認証の依存関係、`read`・`analyze` のスコープ、256KiB の本文の制限、Swagger・ReDoc・OpenAPI の無効化、`compileall`、systemd のユニットの検査、ファイルの所有者が、すべて合格でした。

## 2.7　本番に反映する

> **実行先：VM 230**

```bash
echo "===== VM230: APPLY VALIDATION SANITIZER TO PRODUCTION ====="

echo
echo "--- 1. Restart service ---"
systemctl restart ai-defense-manager.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_STATUS=$RESTART_STATUS"

echo
echo "--- 2. Wait for health endpoint ---"
HEALTH_STATUS=000
for i in $(seq 1 30); do
  HEALTH_STATUS="$(curl --silent --output /dev/null \
    --write-out '%{http_code}' --max-time 2 \
    http://127.0.0.1:8000/health 2>/dev/null || true)"
  if [ "$HEALTH_STATUS" = "200" ]; then
    break
  fi
  sleep 1
done
echo "HEALTH_HTTP_STATUS=$HEALTH_STATUS"

echo
echo "--- 3. Service runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID \
  -p NRestarts -p Result \
  -p ExecMainStartTimestamp --no-pager

echo
echo "--- 4. Listener ---"
ss -lntp | grep '127.0.0.1:8000' || true

echo
echo "PRODUCTION_SANITIZER_SOURCE_SHA256=41ee62dca6cc02818a7f70b4b8d7bb63500d294fb5429300b86e252e44a161ef"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
echo "TOKEN_VALUE_DISPLAYED=NO"
```

`active (running)`（MainPID `2340`、再起動の失敗 0）、`/health` は `HTTP 200`、`127.0.0.1:8000` で待ち受けました。

本番の分析の API に、認証のついた要求を1回送ります。入力の検証で `422` になるので、AI の分析には進みません。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: PRODUCTION VALIDATION SANITIZER TEST ====="

./venv/bin/python - <<'PY'
import json
from pathlib import Path
import httpx

token = Path("/root/ai-defense-client.token").read_text(
    encoding="ascii"
).strip()

marker = "PRODUCTION_VALIDATION_SECRET_MARKER"

response = httpx.post(
    "http://127.0.0.1:8000/api/v1/analysis",
    headers={"Authorization": f"Bearer {token}"},
    json={
        "events": [],
        "internal_probe": marker,
    },
    timeout=10.0,
)

try:
    data = response.json()
except ValueError:
    data = None

body = response.text

print("HTTP_STATUS=", response.status_code)
print("RESPONSE=", json.dumps(data, ensure_ascii=False))
print("SECRET_MARKER_IN_RESPONSE=", marker in body)
print("EXTRA_FIELD_IN_RESPONSE=", "internal_probe" in body)
print("TRACEBACK_IN_RESPONSE=", "Traceback" in body)
print("TOKEN_VALUE_DISPLAYED=NO")

passed = (
    response.status_code == 422
    and data == {"detail": "Invalid request"}
    and marker not in body
    and "internal_probe" not in body
    and "Traceback" not in body
)
print("PRODUCTION_SANITIZER_TEST=", "PASS" if passed else "FAIL")
print("ANALYSIS_EXECUTION=NO")
print("HISTORY_WRITES=NO")
print("WAZUH_REQUESTS=NO")
print("OLLAMA_REQUESTS=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| 正しくない要求 | `HTTP 422` |
| 応答 | `{"detail":"Invalid request"}` |
| 入力した秘密の印・余分な項目の値・traceback | 漏れない |

# 第3章　エラーの応答の最後の点検

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: API ERROR DISCLOSURE FINAL AUDIT ====="

echo
echo "--- 1. HTTP error response declarations ---"
grep -RInE \
  'HTTPException|JSONResponse|PlainTextResponse|Response\(' \
  app --include='*.py' || true

echo
echo "--- 2. Exception disclosure patterns ---"
grep -RInE \
  'str\(e\)|str\(exc\)|repr\(e\)|repr\(exc\)|traceback|format_exc|exc_info|debug=True|reload=True' \
  app --include='*.py' || true

echo
echo "--- 3. Logging and print statements ---"
grep -RInE \
  'logger\.(debug|info|warning|error|exception)|logging\.|print\(' \
  app --include='*.py' || true

echo
echo "--- 4. Token exposure patterns ---"
grep -RInE \
  'Authorization|access_token|secret_hash|token_value|api_token|Bearer' \
  app --include='*.py' || true

echo
echo "--- 5. Service runtime ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result \
  --no-pager

echo
echo "READ_ONLY_AUDIT=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

```bash
cd /opt/ai-defense-manager

echo "===== VM230: HTTP ERROR DETAIL REVIEW ====="

echo
echo "--- analysis.py ---"
nl -ba app/api/analysis.py | sed -n '1,120p'

echo
echo "--- wazuh.py ---"
nl -ba app/api/wazuh.py | sed -n '1,140p'

echo
echo "--- api_auth.py ---"
nl -ba app/core/api_auth.py | sed -n '1,100p'

echo
echo "--- relay error definitions and handling ---"
grep -n -A8 -B5 \
  'class WazuhRelayError\|raise WazuhRelayError\|raise .*Error' \
  app/services/wazuh_relay.py

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

`str(exc)`・`repr(exc)`・traceback をそのまま応答やログに出すところは見つからず、AI の分析の失敗・履歴の保存の失敗・Relay の失敗・認証の失敗・権限の不足・トークンの DB の障害は、すべて決まったメッセージを返していました。

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager

echo "===== VM230: UNHANDLED EXCEPTION CONFIGURATION AUDIT ====="

echo
echo "--- 1. FastAPI application configuration ---"
nl -ba app/main.py | sed -n '80,150p'

echo
echo "--- 2. Uvicorn service command and environment ---"
systemctl cat ai-defense-manager.service

echo
echo "--- 3. Exception handler declarations ---"
grep -RInE \
  '@app\.exception_handler|add_exception_handler|exception_handler\(' \
  app --include='*.py' || true

echo
echo "--- 4. Runtime status ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result \
  --no-pager

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_REQUESTS=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
```

予期しない例外に対するアプリケーション独自の処理はありませんが、FastAPI の `debug=False` で、処理されない例外は `HTTP 500 Internal Server Error` だけを返すことを第1章で確かめています。いまは直す必要はないと判断しました。

# 第4章　ログの保存先と権限

## 4.1　Uvicorn のログ

> **実行先：VM 230**

```bash
echo "===== VM230: UVICORN LOGGING SECURITY AUDIT ====="

echo
echo "--- 1. Effective ExecStart ---"
systemctl show ai-defense-manager.service \
  -p ExecStart --no-pager

echo
echo "--- 2. Uvicorn process command line ---"
tr '\0' ' ' < /proc/2340/cmdline
echo

echo
echo "--- 3. Service journal configuration ---"
systemctl show ai-defense-manager.service \
  -p StandardOutput -p StandardError \
  -p SyslogIdentifier -p LogRateLimitIntervalUSec \
  -p LogRateLimitBurst --no-pager

echo
echo "--- 4. Recent service log metadata (no message contents) ---"
journalctl -u ai-defense-manager.service -n 30 \
  --no-pager -o json |
python3 -c '
import sys, json
for line in sys.stdin:
    try:
        r = json.loads(line)
        print(
            "PRIORITY=" + str(r.get("PRIORITY", "")),
            "UNIT=" + str(r.get("_SYSTEMD_UNIT", "")),
            "MESSAGE_PRESENT=" + str(bool(r.get("MESSAGE"))),
            "MESSAGE_LENGTH=" + str(len(r.get("MESSAGE", ""))),
        )
    except Exception:
        print("JOURNAL_ENTRY_PARSE=FAILED")
'

echo
echo "--- 5. Journal directory permissions ---"
stat -c '%A %U:%G %n' /var/log/journal /run/log/journal 2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "NETWORK_REQUESTS=NO"
```

| 項目 | 結果 |
|---|---|
| 待ち受け | `127.0.0.1:8000` |
| 同時の接続・Keep-Alive | 8・5秒 |
| ログの出力先 | systemd の journal（標準エラーも journal） |
| journal のディレクトリ | `root:systemd-journal` |

`--log-level` は指定されておらず、Uvicorn の既定のログのレベルです。

## 4.2　journal の権限と保存

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL ACCESS AND RETENTION AUDIT ====="

echo
echo "--- 1. Journal disk usage ---"
journalctl --disk-usage

echo
echo "--- 2. Journal configuration ---"
grep -RInE \
  '^[[:space:]]*(Storage|Compress|Seal|SplitMode|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|MaxRetentionSec|MaxFileSec|ForwardToSyslog|ForwardToConsole)[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 3. Journal ACL and permissions ---"
namei -l /var/log/journal
getfacl -cp /var/log/journal 2>/dev/null || true

echo
echo "--- 4. Journal group members ---"
getent group systemd-journal

echo
echo "--- 5. Service account group membership ---"
id ai-defense

echo
echo "--- 6. Journal service status ---"
systemctl is-active systemd-journald.service

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
```

```bash
echo "===== VM230: JOURNAL FILE PERMISSION AUDIT ====="

echo
echo "--- 1. Journal files ---"
find /var/log/journal -type f \
  -printf '%M %u:%g %s %p\n' 2>/dev/null

echo
echo "--- 2. Journal directory tree permissions ---"
find /var/log/journal -type d \
  -printf '%M %u:%g %p\n' 2>/dev/null

echo
echo "--- 3. Effective journald settings ---"
systemd-analyze cat-config systemd/journald.conf

echo
echo "--- 4. Journal runtime limits ---"
systemctl show systemd-journald.service \
  -p MemoryCurrent -p TasksCurrent -p LimitNOFILE \
  --no-pager

echo
echo "READ_ONLY=YES"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 使っている量 | 89.0MB |
| journal のファイル | `root:systemd-journal`・`640` |
| journal のディレクトリ | `2755` |
| `systemd-journal` のグループ | 登録されたユーザーなし |
| `ai-defense` | `systemd-journal` のグループに入っていない |
| 保存の期間・容量の設定 | はっきり書いた設定は無い（第61部で設定する） |

## 4.3　syslog

> **実行先：VM 230**

```bash
echo "===== VM230: SYSLOG FORWARDING AUDIT ====="

echo
echo "--- 1. Syslog services ---"
systemctl is-active rsyslog.service 2>/dev/null || true
systemctl is-active syslog-ng.service 2>/dev/null || true

echo
echo "--- 2. Syslog listeners ---"
ss -lntup | grep -E ':(514|601|6514)\b' || true

echo
echo "--- 3. Syslog configuration files ---"
find /etc/rsyslog.d /etc/syslog-ng \
  -maxdepth 2 -type f -printf '%M %u:%g %p\n' \
  2>/dev/null || true

echo
echo "--- 4. Syslog spool and log directories ---"
stat -c '%A %U:%G %n' \
  /var/log/syslog /var/log/auth.log \
  /var/spool/rsyslog /var/log 2>/dev/null || true

echo
echo "--- 5. Syslog-related processes ---"
ps -eo user,group,pid,args |
  grep -E '[r]syslogd|[s]yslog-ng'

echo
echo "READ_ONLY=YES"
echo "LOG_CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

ログの経路は次のとおりです。

```text
AI Defense Manager
        |
        v
systemd-journald
        |
        | ForwardToSyslog=yes
        v
      rsyslog
        |
        +---- /var/log/syslog
        |
        +---- /var/log/auth.log
```

> **実行先：VM 230**

```bash
echo "===== VM230: SYSLOG READER AND ROUTING AUDIT ====="

echo
echo "--- 1. adm group members ---"
getent group adm

echo
echo "--- 2. syslog group members ---"
getent group syslog

echo
echo "--- 3. AI Defense account groups ---"
id ai-defense

echo
echo "--- 4. rsyslog routing configuration ---"
sed -n '1,240p' /etc/rsyslog.d/50-default.conf
sed -n '1,160p' /etc/rsyslog.d/21-cloudinit.conf
sed -n '1,160p' /etc/rsyslog.d/20-ufw.conf

echo
echo "--- 5. Logrotate configuration ---"
grep -RInE \
  'syslog|auth\.log|rotate|size|daily|weekly|monthly|compress|create' \
  /etc/logrotate.conf /etc/logrotate.d/rsyslog \
  2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| rsyslog | `active`（`syslog` のユーザー）。syslog-ng は無し |
| `/var/log/syslog`・`/var/log/auth.log` | `syslog:adm`・`640` |
| `/var/spool/rsyslog` | `syslog:adm`・`700` |
| 外からの syslog の待ち受け | 無し |
| `adm` のグループ | `syslog`・`aidefense`（`ai-defense` は入っていない） |
| 振り分け | auth・authpriv と、ふつうのログを分けている |
| logrotate | 週ごと・4世代・圧縮 |

## 4.4　切り替えたあとのログの権限

> **実行先：VM 230**

```bash
echo "===== VM230: ROTATED LOG PERMISSION AUDIT ====="

echo
echo "--- 1. Current and rotated syslog files ---"
find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%M %u:%g %s %p\n' | sort

echo
echo "--- 2. Logrotate rsyslog policy ---"
cat /etc/logrotate.d/rsyslog

echo
echo "--- 3. Logrotate timer and service ---"
systemctl status logrotate.timer --no-pager 2>/dev/null || true
systemctl status logrotate.service --no-pager 2>/dev/null || true

echo
echo "--- 4. Logrotate state metadata ---"
stat -c '%A %U:%G %s %n' /var/lib/logrotate/status 2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "ROTATION_TRIGGERED=NO"
echo "SERVICES_RESTARTED=NO"
```

`syslog`・`syslog.1`・`auth.log`・`auth.log.1` は、すべて `syslog:adm`・`640` でした。`logrotate.timer` は `active` です。

# おわりに

第60部で、API のエラーの応答とログの権限を点検し、入力の検証のエラーから値が漏れる問題を直しました。

| 項目 | 結果 |
|---|---|
| エラーの応答 | すべて決まったメッセージ。処理されない例外は `500 Internal Server Error` だけ |
| `422` の応答 | `{"detail":"Invalid request"}` に統一（本番で確かめた） |
| ログ | journal は `640`・`2755`、syslog は `syslog:adm`・`640`。サービスのアカウントはログを読めない |
| 残り | journal の保存の期間・容量がはっきり決まっていない |

次の第61部では、journal の容量の上限を決め、ログの管理の全体を点検します。
