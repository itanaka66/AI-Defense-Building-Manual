---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第47部　AI Defense Managerの既存の実装を調べる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第47部です。第46部で、LLM に渡す Wazuh のアラートの項目を7つに決めました。ここでは、その許可リストを組み込む場所を決めるために、VM 230 の AI Defense Manager の既存の実装を、読み取りだけで調べます。

1. VM 230 のネットワークと、待ち受けているサービスを確かめる
2. API の一覧と入力の形（スキーマ）を調べる
3. モジュールの構成と依存関係、Wazuh のアラートから LLM までのデータの流れを追う
4. いまの変換の処理（項目・イベントの ID・重大度・分類）を確かめ、目標の仕様を決める
5. テストと Git が無いことを確かめ、変更の前の準備を決める

ソースの本文・SQL・秘密の情報は表示しません。ファイルの変更・サービスの再起動・LLM への送信もしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　VM 230 のネットワークとサービス

## 1.1　アドレスと待ち受け

> **実行先：VM 230**

```bash
echo "===== VM230 IDENTITY ====="
hostname
ip -br -4 addr

echo
echo "===== VM230 ROUTING ====="
ip route

echo
echo "===== VM230 LISTENING PORTS ====="
ss -lnt
```

| 項目 | 結果 |
|---|---|
| IPv4 | `192.168.0.33/24`（`enp6s18`）。この時点では DHCP で受け取ったアドレス（あとの部で `192.168.0.221` に固定する） |
| ゲートウェイ | `192.168.0.1` |
| SSH | `0.0.0.0:22` |
| アプリケーション | `127.0.0.1:8000` だけ |

ポート 8000 はループバックのアドレスだけで待ち受けていて、VM 220 から直接つなぐ構成にはなっていません。**8000 番は外に公開しません。**

## 1.2　ポート 8000 のサービス

> **実行先：VM 230**

```bash
echo "===== PORT 8000 PROCESS ====="
PID="$(ss -lntp 2>/dev/null | sed -n 's/.*127\.0\.0\.1:8000.*pid=\([0-9]*\).*/\1/p' | head -1)"

if [ -n "$PID" ]; then
    ps -p "$PID" -o pid,ppid,user,comm,args
    echo
    echo "===== PROCESS EXECUTABLE AND WORKDIR ====="
    readlink -f "/proc/$PID/exe"
    readlink -f "/proc/$PID/cwd"
    echo
    echo "===== SYSTEMD UNIT ====="
    systemctl status "$PID" --no-pager -l 2>&1 | head -35
else
    echo "PORT_8000_PID_NOT_IDENTIFIED"
fi

echo
echo "===== RELEVANT SYSTEMD SERVICES ====="
systemctl list-units --type=service --state=running --no-legend |
    grep -Ei 'ai|defense|uvicorn|fastapi|python|gunicorn' |
    head -40

echo
echo "===== LOCAL HTTP RESPONSE ====="
for path in / /health /openapi.json; do
    echo "--- PATH=$path ---"
    curl -sS --connect-timeout 2 --max-time 5 \
        -o /dev/null \
        -w 'HTTP_STATUS=%{http_code} CONTENT_TYPE=%{content_type}\n' \
        "http://127.0.0.1:8000$path" || true
done

echo
echo "RESPONSE_BODY_DISPLAYED=NO"
echo "ENVIRONMENT_VARIABLES_DISPLAYED=NO"
```

FastAPI と Uvicorn の `AI Defense Manager API` が systemd で自動起動して動き、プロジェクトは `/opt/ai-defense-manager` にあり、`/health` と `/openapi.json` は `HTTP 200` でした。新しい API のサーバーを足す必要はありません。

# 第2章　API と入力の形

## 2.1　API の一覧

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER OPENAPI ROUTE INVENTORY ====="

python3 - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

try:
    with urllib.request.urlopen(url, timeout=5) as response:
        spec = json.load(response)
except Exception as exc:
    print("OPENAPI_READ_FAILED=" + type(exc).__name__)
    raise SystemExit(0)

print("API_TITLE=" + str(spec.get("info", {}).get("title", "unknown")))
print("API_VERSION=" + str(spec.get("info", {}).get("version", "unknown")))

paths = spec.get("paths", {})
print(f"PATH_COUNT={len(paths)}")

for path, methods in sorted(paths.items()):
    for method, operation in sorted(methods.items()):
        if method.lower() not in {
            "get", "post", "put", "patch", "delete", "options", "head"
        }:
            continue

        tags = operation.get("tags", [])
        operation_id = operation.get("operationId", "")
        request_body = operation.get("requestBody", {})
        body_required = request_body.get("required", False)

        print(
            f"{method.upper():7} {path} "
            f"TAGS={','.join(tags)} "
            f"OPERATION_ID={operation_id} "
            f"REQUEST_BODY={bool(request_body)} "
            f"BODY_REQUIRED={body_required}"
        )

print("SCHEMA_PROPERTY_VALUES_DISPLAYED=NO")
print("REQUEST_EXAMPLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

| API | メソッド | 用途 |
|---|---|---|
| `/api/v1/analysis` | POST | AI の分析 |
| `/api/v1/wazuh/analyze` | POST | Wazuh のイベントの分析 |
| `/api/v1/wazuh/events` | GET | Wazuh のイベントの取得 |
| `/health` | GET | 状態の確認 |

Wazuh と連携する API はすでにあります。新しい受け口を作るより、これが7項目の許可リストに合っているかを調べます。

## 2.2　入力の形

> **実行先：VM 230**

```bash
echo "===== EXISTING API INPUT SCHEMA INVENTORY ====="

python3 - <<'PY'
import json
import urllib.request

url = "http://127.0.0.1:8000/openapi.json"

with urllib.request.urlopen(url, timeout=5) as response:
    spec = json.load(response)

schemas = spec.get("components", {}).get("schemas", {})

print("===== REQUEST BODY REFERENCES =====")
for path, methods in sorted(spec.get("paths", {}).items()):
    for method, operation in sorted(methods.items()):
        body = operation.get("requestBody")
        if not body:
            continue

        content = body.get("content", {})
        for content_type, details in content.items():
            schema = details.get("schema", {})
            print(
                f"{method.upper()} {path} "
                f"CONTENT_TYPE={content_type} "
                f"SCHEMA_REF={schema.get('$ref', 'inline')}"
            )

print("\n===== COMPONENT SCHEMAS =====")
for name, schema in sorted(schemas.items()):
    print(f"\nSCHEMA={name}")
    print(f"TYPE={schema.get('type', 'unspecified')}")
    print(f"REQUIRED_FIELDS={','.join(schema.get('required', []))}")

    for prop, definition in sorted(schema.get("properties", {}).items()):
        prop_type = definition.get("type", "unspecified")
        if "$ref" in definition:
            prop_type = definition["$ref"]
        elif "items" in definition:
            item_type = definition["items"].get(
                "type",
                definition["items"].get("$ref", "unspecified")
            )
            prop_type += f"[{item_type}]"

        print(f"  FIELD={prop} TYPE={prop_type}")

print("\nVALUES_AND_EXAMPLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("DATABASE_CONTENT_DISPLAYED=NO")
PY
```

既存の `SecurityEvent` は次の形で、第46部の7項目とは名前も構造も違います。

- 必ず要るもの：`source`・`severity`・`event_category`・`event_summary`
- 任意のもの：`event_id`・`observed_at`・`agent_id`・`agent_name`・`source_ip`・`destination_ip`・`rule_id`・`rule_description`

# 第3章　モジュールとデータの流れ

## 3.1　ソースの構成

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER SOURCE STRUCTURE ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "SecurityEvent",
    "WazuhAnalysisRequest",
    "AIAnalysisRequest",
    "AIAnalysisProposal",
    "analyze_wazuh_events_api_v1_wazuh_analyze_post",
    "get_wazuh_events_api_v1_wazuh_events_get",
    "create_analysis_api_v1_analysis_post",
}

if not root.is_dir():
    print("APP_DIRECTORY_NOT_FOUND")
else:
    for path in sorted(root.rglob("*.py")):
        try:
            source = path.read_text(encoding="utf-8")
            tree = ast.parse(source)
        except Exception as exc:
            print(f"PARSE_ERROR_FILE={path.relative_to(root)} TYPE={type(exc).__name__}")
            continue

        for node in ast.walk(tree):
            if isinstance(node, (ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
                if node.name in targets:
                    kind = type(node).__name__
                    print(
                        f"DEFINITION={node.name} "
                        f"KIND={kind} "
                        f"FILE={path.relative_to(root)} "
                        f"LINE={node.lineno}"
                    )

        for node in ast.walk(tree):
            if isinstance(node, (ast.Import, ast.ImportFrom)):
                names = []
                if isinstance(node, ast.Import):
                    names = [x.name for x in node.names]
                else:
                    names = [node.module or ""] + [x.name for x in node.names]

                joined = " ".join(names).lower()
                if any(x in joined for x in (
                    "sqlalchemy", "sqlite", "psycopg",
                    "asyncpg", "qdrant", "wazuh"
                )):
                    print(
                        f"RELEVANT_IMPORT_FILE={path.relative_to(root)} "
                        f"LINE={node.lineno} "
                        f"MODULE_CATEGORY="
                        f"{','.join(x for x in ('sqlalchemy','sqlite','postgresql','qdrant','wazuh') if x in joined)}"
                    )

print("SOURCE_CODE_CONTENT_DISPLAYED=NO")
print("ENVIRONMENT_VARIABLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

API は `api/analysis.py` と `api/wazuh.py` に分かれ、入力の形は `schemas/` に、分析の履歴は `services/analysis_history.py` にありました。

## 3.2　内部の構造

Python の AST で、関数・クラス・使っているモジュール・DB にアクセスする関数の名前だけを取り出します。

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER INTERNAL STRUCTURE ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

files = [
    "api/analysis.py",
    "api/wazuh.py",
    "services/analysis_history.py",
    "schemas/security_event.py",
    "schemas/wazuh.py",
    "schemas/analysis.py",
]

interesting_calls = {
    "connect", "execute", "executemany", "commit", "rollback",
    "fetchone", "fetchall", "get_alerts", "get_agents",
    "analyze", "create_analysis", "save", "load",
}

for relative in files:
    path = root / relative
    print(f"\nFILE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            print(f"DEFINITION={type(node).__name__}:{node.name}:LINE={node.lineno}")

    modules = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            modules.update(alias.name.split(".")[0] for alias in node.names)
        elif isinstance(node, ast.ImportFrom) and node.module:
            modules.add(node.module.split(".")[0])

    selected = sorted(
        m for m in modules
        if m in {
            "sqlite3", "sqlalchemy", "psycopg", "asyncpg",
            "requests", "httpx", "wazuh", "json", "pydantic"
        }
    )
    print("RELEVANT_MODULES=" + ",".join(selected))

    calls = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            if isinstance(func, ast.Name):
                name = func.id
            elif isinstance(func, ast.Attribute):
                name = func.attr
            else:
                continue

            if name in interesting_calls:
                calls.add(name)

    print("RELEVANT_CALL_NAMES=" + ",".join(sorted(calls)))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("SQL_TEXT_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

分析の履歴の保存には SQLite が使われていました。

## 3.3　依存関係

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER MODULE DEPENDENCY MAP ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

if not root.is_dir():
    print("APP_DIRECTORY_NOT_FOUND")
else:
    for path in sorted(root.rglob("*.py")):
        try:
            tree = ast.parse(path.read_text(encoding="utf-8"))
        except Exception as exc:
            print(f"PARSE_ERROR={path.relative_to(root)}:{type(exc).__name__}")
            continue

        rel = path.relative_to(root)
        definitions = []
        imports = set()
        calls = set()
        routes = []

        for node in ast.walk(tree):
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if node.name not in definitions:
                    definitions.append(node.name)

            if isinstance(node, ast.ImportFrom) and node.module:
                if node.module.startswith(("api", "schemas", "services", "core")):
                    imports.add(node.module)

            if isinstance(node, ast.Call):
                func = node.func
                name = func.attr if isinstance(func, ast.Attribute) else (
                    func.id if isinstance(func, ast.Name) else ""
                )
                if any(x in name.lower() for x in (
                    "wazuh", "analysis", "history", "ollama",
                    "sqlite", "database", "client", "request"
                )):
                    calls.add(name)

            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                for decorator in node.decorator_list:
                    if isinstance(decorator, ast.Call):
                        func = decorator.func
                        name = func.attr if isinstance(func, ast.Attribute) else (
                            func.id if isinstance(func, ast.Name) else ""
                        )
                        if name in ("get", "post", "put", "delete", "patch"):
                            if decorator.args and isinstance(decorator.args[0], ast.Constant):
                                routes.append(f"{name.upper()} {decorator.args[0].value}")

        if definitions or imports or calls or routes:
            print(f"\nMODULE={rel}")
            if definitions:
                print("DEFINITIONS=" + ",".join(definitions))
            if imports:
                print("LOCAL_IMPORTS=" + ",".join(sorted(imports)))
            if calls:
                print("RELEVANT_CALLS=" + ",".join(sorted(calls)))
            if routes:
                print("ROUTES=" + ",".join(routes))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("SQL_TEXT_DISPLAYED=NO")
print("ENVIRONMENT_VARIABLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

| モジュール | 役割 |
|---|---|
| `services/wazuh_relay.py` | Wazuh のアラートの取得と変換 |
| `services/event_sanitizer.py` | イベントの要約の伏せ字、IP アドレスのマスク |
| `services/ai_analysis.py` | AI の分析 |
| `services/analysis_history.py` | SQLite の分析の履歴 |
| `schemas/action.py` | 防御の操作の提案・承認の状態・検証 |
| `schemas/analysis_proposal.py` | AI の分析の結果と、操作の制約 |

## 3.4　伏せ字・取得・分析の仕組み

> **実行先：VM 230**

```bash
echo "===== SANITIZER / RELAY / ANALYSIS INTERFACE AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "services/event_sanitizer.py",
    "services/wazuh_relay.py",
    "services/ai_analysis.py",
    "schemas/security_event.py",
    "schemas/action.py",
    "schemas/analysis_proposal.py",
    "core/config.py",
]

def annotation(node):
    if node is None:
        return "unspecified"
    try:
        result = ast.unparse(node)
        return result[:100]
    except Exception:
        return "unavailable"

for relative in targets:
    path = root / relative
    print(f"\nFILE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [
                arg.arg for arg in (
                    node.args.posonlyargs
                    + node.args.args
                    + node.args.kwonlyargs
                )
            ]
            print(
                f"FUNCTION={node.name} "
                f"ARGS={','.join(args)} "
                f"RETURN={annotation(node.returns)} "
                f"LINE={node.lineno}"
            )

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS={node.name} LINE={node.lineno}")

            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(
                        f"  FIELD={child.target.id} "
                        f"TYPE={annotation(child.annotation)}"
                    )

                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    if child.name.startswith("validate") or child.name.startswith("model_"):
                        print(f"  METHOD={child.name}")

    calls = set()
    imports = set()

    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            name = (
                func.attr if isinstance(func, ast.Attribute)
                else func.id if isinstance(func, ast.Name)
                else ""
            )
            if name:
                calls.add(name)

        elif isinstance(node, ast.ImportFrom) and node.module:
            if node.module.startswith(("services", "schemas", "core")):
                imports.add(node.module)

    print("LOCAL_IMPORTS=" + ",".join(sorted(imports)))
    print("CALL_NAMES=" + ",".join(sorted(calls)))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("FUNCTION_BODIES_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

| 機能 | いまの実装 | 評価 |
|---|---|---|
| Wazuh の取得 | `fetch_wazuh_events()` | そのまま使う |
| Wazuh の変換 | `_convert_alert()` | 許可リストを入れる場所 |
| IP アドレスのマスク | `sanitize_event_summary()` | そのまま使う |
| AI の分析 | `analyze_events()` | そのまま使う |
| AI の出力の検証 | Pydantic の `model_validate()` | そのまま使う |
| 操作の制約 | `validate_action` | 安全のための大事な土台 |
| 承認の管理 | `ApprovalStatus` | 人の承認に使う |

目標の流れは次のとおりです。

```text
Wazuh alerts.json
       │
       ▼
wazuh_relay.py
       │
       ▼
専用のWazuh正規化・検証
       │
       ▼
7フィールド限定のLLM入力DTO
       │
       ▼
ai_analysis.py
       │
       ▼
AIAnalysisProposal
       │
       ▼
決定論的ポリシー検証
       │
       ▼
Action Gateway
```

## 3.5　データの流れを追う

> **実行先：VM 230**

```bash
echo "===== EXISTING EVENT DATAFLOW AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "api/wazuh.py",
    "api/analysis.py",
    "services/wazuh_relay.py",
    "services/ai_analysis.py",
    "services/event_sanitizer.py",
]

for relative in targets:
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, ast.ImportFrom):
            names = ",".join(alias.name for alias in node.names)
            print(
                f"IMPORT_FROM={node.module or '.'} "
                f"SYMBOLS={names}"
            )

        elif isinstance(node, ast.FunctionDef) or isinstance(node, ast.AsyncFunctionDef):
            print(f"\nFUNCTION={node.name}")

            for child in ast.walk(node):
                if isinstance(child, (ast.Assign, ast.AnnAssign, ast.NamedExpr)):
                    targets_list = []

                    raw_targets = (
                        child.targets if isinstance(child, ast.Assign)
                        else [child.target]
                    )

                    for target in raw_targets:
                        if isinstance(target, ast.Name):
                            targets_list.append(target.id)
                        elif isinstance(target, ast.Attribute):
                            targets_list.append(target.attr)

                    if targets_list:
                        print("  ASSIGN_TARGETS=" + ",".join(targets_list))

                elif isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.attr if isinstance(func, ast.Attribute)
                        else func.id if isinstance(func, ast.Name)
                        else "dynamic"
                    )
                    keywords = ",".join(
                        keyword.arg or "**kwargs"
                        for keyword in child.keywords
                    )
                    if name in (
                        "SecurityEvent", "AIAnalysisRequest",
                        "analyze_events", "fetch_wazuh_events",
                        "_convert_alert", "sanitize_event_summary",
                        "model_validate", "model_dump", "post",
                        "json", "dumps", "loads"
                    ):
                        print(
                            f"  CALL={name} "
                            f"KEYWORDS={keywords or 'none'}"
                        )

                elif isinstance(child, ast.Attribute):
                    if child.attr in (
                        "event_summary", "source", "severity",
                        "event_category", "rule_id",
                        "rule_description", "agent_id",
                        "agent_name", "source_ip", "destination_ip",
                        "full_log", "data", "timestamp"
                    ):
                        print(f"  FIELD_ACCESS={child.attr}")

print("\nSOURCE_CODE_DISPLAYED=NO")
print("FUNCTION_BODIES_DISPLAYED=NO")
print("SQL_AND_CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
```

Wazuh の生のアラートは `wazuh_relay.py` で `SecurityEvent` に変換され、そのあと `ai_analysis.py` で `event_summary` が伏せ字にされて AI に送られます。AI に送る直前の伏せ字だけでは、余分な項目が混ざらないことを保証できないので、次の2段にします。

1. Wazuh の取得の直後：許可した項目だけを取り出して確かめる
2. AI に送る直前：いまの伏せ字を残し、入力をもう一度確かめる

# 第4章　いまの変換の処理

## 4.1　入力と出力の項目

> **実行先：VM 230**

```bash
echo "===== WAZUH INPUT / AI OUTPUT FIELD AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "services/wazuh_relay.py": ["_convert_alert"],
    "services/ai_analysis.py": ["analyze_events"],
}

for relative, wanted in targets.items():
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if node.name not in wanted:
            continue

        print(f"\nFUNCTION={node.name}")

        for child in ast.walk(node):
            if isinstance(child, ast.Subscript):
                value = child.value
                base = (
                    ast.unparse(value)
                    if isinstance(value, (ast.Name, ast.Attribute))
                    else "complex"
                )
                key = child.slice
                if isinstance(key, ast.Constant) and isinstance(key.value, str):
                    print(f"  INPUT_KEY={base}[{key.value!r}]")

            elif isinstance(child, ast.Call):
                func = child.func
                name = (
                    func.attr if isinstance(func, ast.Attribute)
                    else func.id if isinstance(func, ast.Name)
                    else "dynamic"
                )

                if name in (
                    "SecurityEvent", "sanitize_event_summary",
                    "model_dump", "dumps", "post", "json"
                ):
                    print(f"  CALL={name}")
                    for keyword in child.keywords:
                        if keyword.arg:
                            try:
                                expression = ast.unparse(keyword.value)
                            except Exception:
                                expression = "unavailable"
                            print(
                                f"    ARG={keyword.arg} "
                                f"EXPRESSION={expression[:180]}"
                            )

            elif isinstance(child, ast.Dict):
                keys = []
                for key in child.keys:
                    if isinstance(key, ast.Constant) and isinstance(key.value, str):
                        keys.append(key.value)
                if keys:
                    print("  DICT_KEYS=" + ",".join(keys))

print("\nALERT_VALUES_DISPLAYED=NO")
print("TOKENS_OR_CREDENTIALS_DISPLAYED=NO")
print("SOURCE_FILES_MODIFIED=NO")
print("DATABASE_ACCESSED=NO")
PY
```

`_convert_alert()` は7項目のほかに `agent_name` も `SecurityEvent` に渡していました。AI に送る内容は `event_id`・`observed_at`・`severity`・`rule_id`・`event_category`・`event_summary` の6項目です。Wazuh の生のデータをまるごと送ってはいませんが、7項目だけに限った入力の境目にはなっていません。

| Wazuh の項目 | VM 230 の中の項目 |
|---|---|
| `timestamp` | `observed_at` |
| `rule.id` | `rule_id` |
| `rule.level` | `severity` |
| `rule.groups` | `event_category` |
| `rule.description` | `rule_description` |
| `decoder.name` | 保存しない |
| `agent.id` | `agent_id` |

`agent_name`・IP アドレス・`full_log`・`data`・`location`・`predecoder` は入力の境目で除きます。

## 4.2　イベントの ID

> **実行先：VM 230**

```bash
echo "===== EVENT ID / WAZUH KEY / SANITIZER AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "services/wazuh_relay.py": ["_severity", "_convert_alert"],
    "services/event_sanitizer.py": ["sanitize_event_summary"],
    "schemas/security_event.py": [],
    "schemas/analysis_proposal.py": [],
}

for relative, wanted in targets.items():
    path = root / relative
    print(f"\nMODULE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if wanted and node.name not in wanted:
                continue

            print(f"\nFUNCTION={node.name}")

            for child in ast.walk(node):
                if isinstance(child, ast.Subscript):
                    try:
                        expression = ast.unparse(child)
                    except Exception:
                        expression = "unavailable"
                    print(f"  SUBSCRIPT={expression[:160]}")

                elif isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.attr if isinstance(func, ast.Attribute)
                        else func.id if isinstance(func, ast.Name)
                        else ""
                    )
                    if name in (
                        "UUID", "uuid4", "Field", "ip_address",
                        "sanitize_event_summary", "strip", "sub",
                        "SecurityEvent"
                    ):
                        print(f"  CALL={name}")

        elif isinstance(node, ast.ClassDef):
            print(f"\nCLASS={node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign):
                    if isinstance(child.target, ast.Name):
                        try:
                            default = (
                                ast.unparse(child.value)
                                if child.value is not None else "REQUIRED"
                            )
                        except Exception:
                            default = "UNAVAILABLE"
                        print(
                            f"  FIELD={child.target.id} "
                            f"DEFAULT={default[:100]}"
                        )

                elif isinstance(child, ast.FunctionDef):
                    print(f"  METHOD={child.name}")

print("\nEVENT_CONTENT_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

- `SecurityEvent.event_id` は `uuid4` で自動で作られる
- Wazuh の `rule.id` は別の項目として持つ
- AI の提案の `evidence_event_ids` は UUID を求める

**Wazuh のルールの ID をイベントの UUID として使ってはいけません。** また、AI の提案の `ttl_seconds` は最大900秒、`requires_human_approval` は既定で `True` です。これらの制約は残します。

## 4.3　Wazuh の項目の使い方

> **実行先：VM 230**

```bash
echo "===== WAZUH RELAY FIELD ACCESS AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/wazuh_relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

wanted = {"_convert_alert", "fetch_wazuh_events"}

for node in tree.body:
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue
    if node.name not in wanted:
        continue

    print(f"\nFUNCTION={node.name}")

    for child in ast.walk(node):
        if isinstance(child, ast.Call):
            func = child.func
            name = (
                func.attr if isinstance(func, ast.Attribute)
                else func.id if isinstance(func, ast.Name)
                else ""
            )

            if name == "get":
                base = (
                    ast.unparse(func.value)
                    if isinstance(func, ast.Attribute)
                    else "unknown"
                )
                key = (
                    ast.literal_eval(child.args[0])
                    if child.args and isinstance(child.args[0], ast.Constant)
                    else "dynamic"
                )
                print(f"  GET_BASE={base} KEY={key!r}")

            elif name == "SecurityEvent":
                for keyword in child.keywords:
                    print(f"  SECURITY_EVENT_FIELD={keyword.arg}")

            elif name in ("json", "loads", "read_text"):
                print(f"  CALL={name}")

        elif isinstance(child, ast.Subscript):
            try:
                base = ast.unparse(child.value)
                key = ast.literal_eval(child.slice)
            except Exception:
                continue
            if isinstance(key, str):
                print(f"  SUBSCRIPT_BASE={base} KEY={key!r}")

print("\nALERT_VALUES_DISPLAYED=NO")
print("TOKEN_CONTENT_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

`_convert_alert()` は `timestamp`・`rule.level`・`rule.id`・`rule.description`・`agent.id`・`agent.name`・`location`・`decoder.name` を参照していました。`rule.groups` は直接読まず、分類のための辞書を通していました。

## 4.4　重大度と分類の変換

> **実行先：VM 230**

```bash
echo "===== EXISTING CATEGORY / SEVERITY MAPPING AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/wazuh_relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

for node in tree.body:
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue

    if node.name not in ("_severity", "_convert_alert"):
        continue

    print(f"\nFUNCTION={node.name}")

    for child in ast.walk(node):
        if isinstance(child, ast.Assign):
            for target in child.targets:
                if not isinstance(target, ast.Name):
                    continue

                if target.id not in ("category_map",):
                    continue

                print(f"  CONSTANT_MAP={target.id}")

                if isinstance(child.value, ast.Dict):
                    for key, value in zip(child.value.keys, child.value.values):
                        try:
                            k = ast.literal_eval(key)
                            v = ast.literal_eval(value)
                            print(f"    {k!r} -> {v!r}")
                        except Exception:
                            print("    NON_LITERAL_ENTRY=YES")

        elif isinstance(child, ast.Match):
            print("  MATCH_STATEMENT=YES")

        elif isinstance(child, ast.Compare):
            try:
                expression = ast.unparse(child)
            except Exception:
                continue

            if any(term in expression.lower() for term in ("level", "severity")):
                print(f"  COMPARISON={expression[:180]}")

print("\nALERT_VALUES_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

いまの仕様として残すもの：

| Wazuh の Level | 中の重大度 |
|---|---|
| 0〜3 | info |
| 4〜7 | low |
| 8〜11 | medium |
| 12〜14 | high |
| 15〜16 | critical |

| Wazuh 由来の分類 | 中の分類 |
|---|---|
| pvedaemon | virtualization_management |
| pam | authentication |
| sshd | remote_access |
| useradd | account_management |
| open-userdel | account_management |

`rule.groups` は複数の値を持つので、許可したグループだけで分類し、知らない値をそのまま中の分類に流さないようにします。

# 第5章　変更の前の準備

## 5.1　テストとバージョン管理

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER TEST INVENTORY ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager")

test_dirs = [
    root / "tests",
    root / "app" / "tests",
]

found = set()

for directory in test_dirs:
    if not directory.is_dir():
        continue

    for path in sorted(directory.rglob("test_*.py")):
        found.add(path)

for path in sorted(found):
    print(f"\nTEST_FILE={path.relative_to(root)}")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name.startswith("test_"):
                print(f"  TEST={node.name}")

                names = set()
                for child in ast.walk(node):
                    if isinstance(child, ast.Name):
                        names.add(child.id)
                    elif isinstance(child, ast.Attribute):
                        names.add(child.attr)

                relevant = sorted(
                    name for name in names
                    if any(term in name.lower() for term in (
                        "wazuh", "severity", "category", "analysis",
                        "event", "sanitize", "proposal", "payload",
                        "uuid", "ollama"
                    ))
                )
                if relevant:
                    print("    REFERENCES=" + ",".join(relevant))

print(f"\nTEST_FILE_COUNT={len(found)}")
print("TESTS_EXECUTED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("FILES_MODIFIED=NO")
PY

echo
echo "===== PROJECT VERSION CONTROL STATUS ====="
if git -C /opt/ai-defense-manager rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C /opt/ai-defense-manager status --short
else
    echo "GIT_REPOSITORY=NO"
fi
```

テストのファイルは無く、Git のリポジトリもありませんでした。コードを変えたときに、Git で元に戻すことも、既存のテストで守ることもできません。そこで、次のテストを新しく用意する方針にします。

| テスト | 確かめること |
|---|---|
| 入力の許可リスト | 7項目のほかを混ぜない |
| 必須の項目 | 欠け・型の違い・正しくない値を拒む |
| 秘密の情報を除く | `full_log`・`data`・IP・ユーザー名などを AI に送らない |
| 重大度の変換 | 0〜16 の境目 |
| 分類の変換 | いまの5分類と、知らない分類 |
| UUID | イベントの ID と証拠の ID の対応 |
| AI に送る内容 | 実際に通信せず、送る JSON を調べる |
| 操作の安全 | TTL の上限900秒、承認が要ることを保つ |

## 5.2　空き容量と対象のファイル

> **実行先：VM 230**

```bash
echo "===== PRE-IMPLEMENTATION SAFETY INVENTORY ====="

echo "--- Project filesystem ---"
df -h /opt/ai-defense-manager /var/backups

echo
echo "--- Target file metadata ---"
for f in \
  /opt/ai-defense-manager/app/services/wazuh_relay.py \
  /opt/ai-defense-manager/app/services/event_sanitizer.py \
  /opt/ai-defense-manager/app/services/ai_analysis.py \
  /opt/ai-defense-manager/app/schemas/security_event.py \
  /opt/ai-defense-manager/app/api/wazuh.py
do
  if [ -f "$f" ]; then
    stat -c 'FILE=%n SIZE=%s MODE=%a OWNER=%U:%G MTIME=%y' "$f"
    sha256sum "$f"
  else
    echo "MISSING=$f"
  fi
done

echo
echo "--- Existing backup directories ---"
for d in /var/backups/ai-defense-manager /opt/ai-defense-manager/backups; do
  if [ -d "$d" ]; then
    stat -c 'DIRECTORY=%n MODE=%a OWNER=%U:%G' "$d"
  else
    echo "NOT_FOUND=$d"
  fi
done

echo
echo "--- Service state ---"
systemctl is-active ai-defense-manager.service
```

| 項目 | 結果 |
|---|---|
| VM 230 の空き | 約 39GB |
| 対象のファイル | 5つ |
| SHA256 | 5つとも取得 |
| バックアップの専用のディレクトリ | まだ無い |
| AI Defense Manager | `active` |
| Git | 無し |

# おわりに

第47部で、VM 230 の AI Defense Manager の既存の実装を調べました。

| 項目 | 結果 |
|---|---|
| API | FastAPI・Uvicorn、`127.0.0.1:8000` だけ。Wazuh の取得・分析の API がある |
| 許可リストを入れる場所 | `services/wazuh_relay.py` の `_convert_alert()`（取得の直後）と、`services/ai_analysis.py` の AI に送る直前 |
| 残すもの | 伏せ字の処理、`uuid4` のイベントの ID、重大度の変換、TTL 900秒、人の承認 |
| 準備 | テスト・Git が無いので、変える前にバックアップをとり、独立したテストで確かめる |

次の第48部では、変える前のバックアップをとり、Wazuh のイベントの変換を7項目に絞って、合成したデータで試験します。
