---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第53部　分析から保存までの流れを点検する"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第53部です。第52部で、VM 230 が実際の Wazuh のアラートを受け取れるようになりました。LLM の分析に進む前に、VM 230 の中で、受け取ったアラートが分析・保存・防御の提案へどうつながるかを、読み取りだけで点検します。

1. イベントの変換から AI の分析までの処理の流れを追う
2. API から保存・防御の操作の提案までの経路と、外への公開・DB の権限を確かめる
3. systemd による隔離の設定を確かめる
4. 伏せ字の処理を、合成したデータで試す
5. LLM の出力が保存・返却されるところの安全を点検する

実際のアラートの取り直し・DB へのアクセス・Ollama の推論・設定の変更・サービスの再起動はしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　処理の流れ

## 1.1　関数と呼び出しの関係

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT PIPELINE STATIC AUDIT ====="

cd /opt/ai-defense-manager

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")
targets = [
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "services/event_service.py",
    "services/ai_analysis.py",
    "schemas/security_event.py",
    "schemas/action.py",
]

keywords = (
    "alert", "event", "sanitize", "normal", "valid", "analy",
    "process", "save", "insert", "persist", "transform",
    "schema", "model", "proposal", "action"
)

for relative in targets:
    path = root / relative
    print(f"\n--- {relative} ---")
    if not path.is_file():
        print("FILE=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print("AST_PARSE=FAILED", type(exc).__name__)
        continue

    print("AST_PARSE=PASS")

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [arg.arg for arg in node.args.args]
            print(
                f"FUNCTION line={node.lineno} "
                f"name={node.name} args={args}"
            )
        elif isinstance(node, ast.ClassDef):
            print(f"CLASS line={node.lineno} name={node.name}")
            for child in node.body:
                if isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    args = [arg.arg for arg in child.args.args]
                    print(
                        f"  METHOD line={child.lineno} "
                        f"name={child.name} args={args}"
                    )

    print("RELEVANT_CALLS:")
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            if isinstance(func, ast.Name):
                name = func.id
            elif isinstance(func, ast.Attribute):
                name = func.attr
            else:
                continue
            if any(word in name.lower() for word in keywords):
                print(f"  line={node.lineno} call={name}")

print("\n--- Service and schema file inventory ---")
for folder in (root / "services", root / "schemas"):
    if folder.is_dir():
        print(f"[{folder.name}]")
        for path in sorted(folder.glob("*.py")):
            print(path.name)

print("\nSOURCE_MODIFIED=NO")
print("DATABASE_REQUESTED=NO")
print("OLLAMA_REQUESTED=NO")
print("LIVE_ALERTS_REQUESTED=NO")
PY
```

独立した `event_service.py` は無く、主に次の2段で処理されていました。

1. `wazuh_relay.py` の `_convert_alert()` が、受け取ったアラートを `SecurityEvent` に変換する
2. `ai_analysis.py` の `analyze_events()` が、分析に使う内容を組み立て、モデルの出力をスキーマで確かめる

## 1.2　実装を読む

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT PIPELINE IMPLEMENTATION REVIEW ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh Relay: conversion and fetch ---"
nl -ba app/services/wazuh_relay.py | sed -n '1,190p'

echo
echo "--- Event sanitizer ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,180p'

echo
echo "--- AI analysis: payload and analysis flow ---"
nl -ba app/services/ai_analysis.py | sed -n '1,190p'

echo
echo "--- Security event schema ---"
nl -ba app/schemas/security_event.py | sed -n '1,150p'

echo
echo "--- Analysis schema ---"
nl -ba app/schemas/analysis.py | sed -n '1,200p'

echo
echo "--- Analysis proposal schema ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,200p'

echo
echo "--- Analysis history service ---"
nl -ba app/services/analysis_history.py | sed -n '1,200p'

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

- Wazuh の7項目から `SecurityEvent` を作り、許可していない項目は `extra="forbid"` で拒む
- AI に渡す内容は、はっきり決めた6項目だけ
- イベントの要約は、AI に送る前と履歴に保存する前に伏せ字にする
- AI の提案は Pydantic で確かめ、証拠のイベントの ID が入力に含まれることも確かめる
- 一時的な遮断の提案には、グローバルの IP、TTL 1〜900秒、別々の証拠2件が要る

# 第2章　API・保存・公開の範囲

## 2.1　API から分析・保存へ

> **実行先：VM 230**

```bash
echo "===== VM230: API TO ANALYSIS AND ACTION FLOW AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- API/router file inventory ---"
find app -maxdepth 4 -type f -name '*.py' -print | sort

echo
echo "--- Route decorators and relevant service calls ---"
python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")
keywords = (
    "fetch_wazuh_events",
    "analyze_events",
    "save_analysis",
    "initialize_database",
    "action",
    "approval",
    "execute",
    "gateway",
    "rollback",
)

for path in sorted(root.rglob("*.py")):
    try:
        source = path.read_text(encoding="utf-8")
        tree = ast.parse(source)
    except Exception:
        continue

    matches = []
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            calls = []
            for child in ast.walk(node):
                if isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.id if isinstance(func, ast.Name)
                        else func.attr if isinstance(func, ast.Attribute)
                        else ""
                    )
                    if any(k in name.lower() for k in keywords):
                        calls.append(name)
            decorators = []
            for dec in node.decorator_list:
                try:
                    decorators.append(ast.unparse(dec))
                except Exception:
                    pass
            if calls or decorators:
                matches.append((
                    node.lineno, node.name, decorators, sorted(set(calls))
                ))

    if matches:
        print(f"\n--- {path.relative_to(root)} ---")
        for line, name, decorators, calls in matches:
            print(f"line={line} function={name}")
            for dec in decorators:
                print(f"  ROUTE_OR_DECORATOR={dec}")
            if calls:
                print(f"  RELEVANT_CALLS={calls}")

print("\nSOURCE_MODIFIED=NO")
print("DATABASE_REQUESTED=NO")
print("OLLAMA_REQUESTED=NO")
print("LIVE_ALERTS_REQUESTED=NO")
PY

echo
echo "--- Analysis history: remaining save logic ---"
nl -ba app/services/analysis_history.py | sed -n '185,360p'

echo
echo "--- Main application entrypoint ---"
if [ -f app/main.py ]; then
    nl -ba app/main.py | sed -n '1,240p'
else
    echo "app/main.py not found"
fi

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| API | 処理 |
|---|---|
| `/api/v1/wazuh/events` | Wazuh のイベントを取るだけ |
| `/api/v1/wazuh/analyze` | 取ったイベントを AI の分析に渡す |
| `/api/v1/analysis` | 受け取ったイベントを直接 AI で分析する |

DB の初期化はアプリケーションの起動のときに行われます。`save_analysis()` は、分析の結果・証拠・操作の提案・承認の記録・監査のログを保存します。

## 2.2　ルートと、操作の実行の境目

> **実行先：VM 230**

```bash
echo "===== VM230: API ROUTE AND ACTION EXECUTION BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Wazuh API routes ---"
nl -ba app/api/wazuh.py | sed -n '1,240p'

echo
echo "--- Analysis API routes ---"
nl -ba app/api/analysis.py | sed -n '1,240p'

echo
echo "--- Action schema ---"
nl -ba app/schemas/action.py | sed -n '1,180p'

echo
echo "--- All references to history persistence ---"
grep -RInE 'save_analysis|initialize_database' app \
  --include='*.py' || true

echo
echo "--- Action execution / gateway references ---"
grep -RInEi 'execute_action|action_gateway|firewall|iptables|nft|block_ip|rollback|approve|approval' app \
  --include='*.py' || true

echo
echo "--- API route registration and middleware ---"
grep -RInE 'include_router|add_middleware|Depends\(|APIKey|HTTPBearer|OAuth2|CORSMiddleware' app \
  --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_REQUESTED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

2つの分析の API は、どちらも `save_analysis()` を呼んでいました。一方、次の2つがわかりました。

1. **API の認証**：FastAPI のルートに、認証の依存関係やミドルウェアは無い
2. **操作の実行**：承認の状態を DB に記録するところまでで、Action Gateway・承認の API・ファイアウォールの操作は無い

## 2.3　外への公開と DB の権限

> **実行先：VM 230**

```bash
echo "===== VM230: API EXPOSURE AND DATABASE PERMISSION AUDIT ====="

echo
echo "--- API listener ---"
ss -lntp '( sport = :8000 )'

echo
echo "--- AI Defense Manager process ---"
systemctl show ai-defense-manager.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p User \
  -p Group

PID="$(systemctl show ai-defense-manager.service -p MainPID --value)"

if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    echo
    echo "--- Process identity ---"
    ps -p "$PID" -o pid,ppid,user,group,stat,comm
fi

echo
echo "--- Database file metadata only ---"
if [ -e /opt/ai-defense-manager/data/ai-defense.db ]; then
    stat -c 'type=%F owner=%U:%G mode=%a size=%s' \
      /opt/ai-defense-manager/data/ai-defense.db
else
    echo "DATABASE_FILE=NOT_FOUND"
fi

if [ -d /opt/ai-defense-manager/data ]; then
    stat -c 'directory_owner=%U:%G directory_mode=%a' \
      /opt/ai-defense-manager/data
fi

echo
echo "DATABASE_CONTENT_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "CONFIGURATION_CHANGED=NO"
echo "SERVICE_RESTARTED=NO"
echo "OLLAMA_REQUESTED=NO"
```

| 項目 | 結果 |
|---|---|
| API の待ち受け | `127.0.0.1:8000` だけ（LAN には出ていない） |
| 実行のユーザー | 専用の `ai-defense` |
| SQLite の DB | `ai-defense:ai-defense`・`600` |
| DB のディレクトリ | `750` |

API に認証が無いことは残ります。localhost だけでも同じ VM のほかのプロセスからはアクセスできるので、ほかと連携する前に認証を考える必要があります（第56部〜で行います）。

## 2.4　承認の状態と保存

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVAL STATE AND PERSISTENCE CONSISTENCY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Analysis proposal schema ---"
nl -ba app/schemas/analysis_proposal.py | sed -n '1,180p'

echo
echo "--- Database schema and save logic ---"
nl -ba app/services/analysis_history.py | sed -n '1,245p'

echo
echo "--- Action schema references ---"
grep -RInE 'ActionProposal|ApprovalStatus|requires_human_approval|proposal_status|approval_decision' app \
  --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

分析の結果の保存はトランザクションの中で行われ、操作を実行する API やファイアウォールの操作はコードにありませんでした。

# 第3章　systemd による隔離

> **実行先：VM 230**

```bash
echo "===== VM230: SERVICE SANDBOX AND CONFIGURATION AUDIT ====="

echo
echo "--- Service security properties ---"
systemctl show ai-defense-manager.service \
  -p User -p Group -p NoNewPrivileges \
  -p PrivateTmp -p PrivateDevices \
  -p ProtectSystem -p ProtectHome \
  -p ReadWritePaths -p ReadOnlyPaths \
  -p RestrictAddressFamilies \
  -p CapabilityBoundingSet \
  -p AmbientCapabilities \
  -p SystemCallFilter \
  -p ProtectKernelTunables \
  -p ProtectKernelModules \
  -p ProtectControlGroups

echo
echo "--- Unit file (environment values redacted) ---"
UNIT="$(systemctl show ai-defense-manager.service -p FragmentPath --value)"
if [ -n "$UNIT" ] && [ -f "$UNIT" ]; then
    sed -E \
      -e '/^[[:space:]]*Environment=/s/=.*/=<REDACTED>/' \
      -e '/^[[:space:]]*EnvironmentFile=/s/=.*/=<REDACTED>/' \
      "$UNIT"
else
    echo "UNIT_FILE_NOT_FOUND"
fi

echo
echo "--- Configuration declarations (values redacted) ---"
grep -nE '^[[:space:]]*[A-Za-z_][A-Za-z0-9_]*[[:space:]]*:' \
  /opt/ai-defense-manager/app/core/config.py |
  sed -E 's/(:|=).*/\1 <VALUE_REDACTED>/'

echo
echo "--- Sensitive output guard ---"
echo "CREDENTIAL_VALUES=NOT_DISPLAYED"
echo "ENVIRONMENT_VALUES=NOT_DISPLAYED"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "DATABASE_READ=NO"
echo "OLLAMA_REQUESTED=NO"
```

| 設定 | 状態 |
|---|---|
| `ProtectSystem=strict`・`ProtectHome=yes` | あり |
| 書き込める場所 | DB の `/opt/ai-defense-manager/data` だけ |
| Linux の capabilities | 空 |
| `NoNewPrivileges=yes` | あり |
| `PrivateTmp`・`PrivateDevices`・`ProtectProc=invisible` | あり |
| メモリ・タスクの上限 | 1GiB・64 |
| `RestrictAddressFamilies` | `AF_INET`（IPv4 だけ） |

AI Defense Manager に root の権限やネットワークの管理の capability は付いていません。`AF_INET` だけなので IPv6 のソケットは使えませんが、いまの Relay・Ollama への接続は IPv4 です。

# 第4章　伏せ字の処理を試す

## 4.1　入力と出力の安全の点検

> **実行先：VM 230**

```bash
echo "===== VM230: LLM OUTPUT AND DATA FLOW SAFETY AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- AI analysis service ---"
nl -ba app/services/ai_analysis.py | sed -n '1,300p'

echo
echo "--- Event sanitizer ---"
nl -ba app/services/event_sanitizer.py | sed -n '1,240p'

echo
echo "--- Analysis request schema ---"
nl -ba app/schemas/analysis.py | sed -n '1,220p'

echo
echo "--- Security event schema ---"
nl -ba app/schemas/security_event.py | sed -n '1,220p'

echo
echo "--- Sanitizer call sites ---"
grep -RInE 'sanitize_event_summary|sanitize.*summary|sanitize.*reasoning|sanitize.*proposal' \
  app --include='*.py' || true

echo
echo "SOURCE_MODIFIED=NO"
echo "DATABASE_READ=NO"
echo "DATABASE_MODIFIED=NO"
echo "OLLAMA_REQUESTED=NO"
echo "LIVE_ALERTS_REQUESTED=NO"
```

イベントの入力の側は次のとおりでした。

- イベントの要約は LLM に送る前に伏せ字にする（Bearer のトークン・よくある秘密の情報・メールアドレス・IP アドレス）
- LLM に渡す内容は、許可リストで組み立てる
- Wazuh のイベントの IP・エージェントの名前は LLM に送らない
- LLM の答えは JSON Schema と Pydantic で確かめる

一方、LLM の出力の側に対策が要ることがわかりました（第5章）。

## 4.2　モデルと設定

> **実行先：VM 230**

```bash
echo "===== VM230: SANITIZER AND MODEL CONFIGURATION STATIC AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Configuration source (secret values masked) ---"
sed -E \
  -e 's/(password|token|secret|api[_-]?key)([[:space:]]*:[[:space:]]*).*/\1\2<REDACTED>/I' \
  -e 's/(password|token|secret|api[_-]?key)([[:space:]]*=[[:space:]]*).*/\1\2<REDACTED>/I' \
  app/core/config.py

echo
echo "--- Model and Ollama configuration references ---"
grep -RInE 'MODEL_NAME|ollama_base_url|analysis_timeout_seconds|OLLAMA_MODEL|qwen3:8b' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null |
  sed -E 's/(token|password|secret|api[_-]?key)([^,; ]*)/REDACTED/Ig'

echo
echo "--- Existing sanitizer tests ---"
find . -maxdepth 4 -type f \
  \( -iname '*sanitiz*test*.py' -o -iname 'test*sanitiz*.py' \) \
  -print

echo
echo "--- Test framework configuration ---"
grep -nE 'pytest|testpaths|python_files|ruff|mypy' \
  pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null || true

echo
echo "SOURCE_MODIFIED=NO"
echo "TESTS_EXECUTED=NO"
echo "DATABASE_READ=NO"
echo "OLLAMA_REQUESTED=NO"
```

モデルの名前は `ai_analysis.py` に `qwen3:8b` と書かれていて、`config.py` に設定の項目はありませんでした。Ollama の接続先は `192.168.0.180:11434` です。ここは変えません。

## 4.3　合成したデータで試す（14件）

本番のコードは変えず、合成したデータで、秘密の情報・メール・IPv4/IPv6 のマスク、制御文字、512文字の上限、ふつうの文章が残ることを試します。

> **実行先：VM 230**

```bash
echo "===== VM230: EVENT SANITIZER SYNTHETIC TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

tests = [
    ("bearer_token", "Authorization Bearer abc.def-123"),
    ("password_assignment", "password=hunter2"),
    ("api_key_assignment", "api_key: secret-value"),
    ("aws_key", "AKIA1234567890ABCDEF"),
    ("github_key", "ghp_" + "A" * 30),
    ("openai_key", "sk-" + "B" * 30),
    ("email", "contact user@example.com"),
    ("ipv4", "connection from 203.0.113.10"),
    ("ipv6", "connection from 2001:db8::1"),
    ("control_chars", "alpha\x00beta\ncharlie"),
    ("length_limit", "A" * 600),
    ("empty_string", ""),
    ("non_string", None),
    ("normal_text", "Wazuh authentication failure detected"),
]

checks = {}

for name, value in tests:
    try:
        result = sanitize_event_summary(value)

        if name in {
            "bearer_token", "password_assignment", "api_key_assignment",
            "aws_key", "github_key", "openai_key"
        }:
            passed = "[REDACTED_SECRET]" in result

        elif name == "email":
            passed = "[REDACTED_EMAIL]" in result

        elif name in {"ipv4", "ipv6"}:
            passed = "[REDACTED_IP]" in result

        elif name == "control_chars":
            passed = "\x00" not in result and "\n" not in result

        elif name == "length_limit":
            passed = len(result) <= 512

        elif name in {"empty_string", "non_string"}:
            passed = result == "[REDACTED_EVENT]"

        elif name == "normal_text":
            passed = result == value

        else:
            passed = False

        checks[name] = passed
        print(f"{name}={'PASS' if passed else 'FAIL'}")

    except Exception as exc:
        checks[name] = False
        print(f"{name}=ERROR ({type(exc).__name__})")

print()
print(f"TESTS_TOTAL={len(checks)}")
print(f"TESTS_PASSED={sum(checks.values())}")
print(f"TESTS_FAILED={len(checks) - sum(checks.values())}")
print("TEST_INPUT_VALUES_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

14件すべて合格でした。

## 4.4　元の値が残らないか（10件）

> **実行先：VM 230**

```bash
echo "===== VM230: SANITIZER REDACTION COMPLETENESS TEST ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
from app.services.event_sanitizer import sanitize_event_summary

cases = [
    ("bearer", "Bearer abc.def-123", "abc.def-123"),
    ("password", "password=hunter2", "hunter2"),
    ("quoted_secret", 'secret: "quoted-secret-value"', "quoted-secret-value"),
    ("api_key", "api_key=synthetic-api-key-123", "synthetic-api-key-123"),
    ("aws_key", "AKIA1234567890ABCDEF", "AKIA1234567890ABCDEF"),
    ("github_key", "ghp_" + "A" * 30, "ghp_" + "A" * 30),
    ("openai_key", "sk-" + "B" * 30, "sk-" + "B" * 30),
    ("email", "user@example.com", "user@example.com"),
    ("ipv4", "203.0.113.10", "203.0.113.10"),
    ("ipv6", "2001:db8::1", "2001:db8::1"),
]

failed = []

for name, source, secret in cases:
    result = sanitize_event_summary(source)
    marker = (
        "[REDACTED_SECRET]" if name in {
            "bearer", "password", "quoted_secret", "api_key",
            "aws_key", "github_key", "openai_key"
        }
        else "[REDACTED_EMAIL]" if name == "email"
        else "[REDACTED_IP]"
    )

    marker_present = marker in result
    original_absent = secret not in result
    passed = marker_present and original_absent

    print(
        f"{name}={'PASS' if passed else 'FAIL'} "
        f"marker={marker_present} original_absent={original_absent}"
    )

    if not passed:
        failed.append(name)

print()
print(f"TESTS_TOTAL={len(cases)}")
print(f"TESTS_FAILED={len(failed)}")
print(f"FAILED_CASE_NAMES={failed}")
print("SECRET_VALUES_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("OLLAMA_ACCESSED=NO")
PY

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

10件すべて合格で、伏せ字の印が出て、元の秘密の情報が残らないことを確かめました。わかっている形にしか効かないので、知らない形の秘密の情報まで消せるとは限りません。

# 第5章　LLM の出力の点検

## 5.1　保存の直前の処理

> **実行先：VM 230**

```bash
echo "===== VM230: LLM OUTPUT TRUST-BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

targets = {
    "app/services/ai_analysis.py": {
        "analyze_events",
        "_build_event_payload",
    },
    "app/services/analysis_history.py": {
        "save_analysis",
    },
    "app/schemas/analysis_proposal.py": {
        "AIAnalysisProposal",
        "validate_action_constraints",
    },
}

for filename, wanted in targets.items():
    path = Path(filename)
    print(f"\n--- {filename} ---")

    if not path.is_file():
        print("FILE_NOT_FOUND")
        continue

    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    found = set()

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            if node.name in wanted:
                found.add(node.name)
                print(f"\n### {node.name} (line {node.lineno})")
                print(ast.get_source_segment(source, node))

    missing = wanted - found
    if missing:
        print("NOT_FOUND:", sorted(missing))

print("\n--- OUTPUT SANITIZER REFERENCES ---")
for filename in [
    "app/services/ai_analysis.py",
    "app/services/analysis_history.py",
    "app/routers/analysis.py",
]:
    path = Path(filename)
    if not path.is_file():
        continue

    for number, line in enumerate(
        path.read_text(encoding="utf-8").splitlines(), 1
    ):
        if any(word in line.lower() for word in (
            "sanitize", "model_validate", "model_dump",
            "summary", "reasoning", "save_analysis"
        )):
            print(f"{filename}:{number}: {line.strip()[:240]}")

PY

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

問題が2つ見つかりました。

1. **LLM の出力をそのまま保存する**：`proposal.summary` と `proposal.reasoning` は、秘密の情報が入っていても伏せ字にされずに SQLite に保存される
2. **承認が要るかどうかを LLM が決められる**：IP の遮断のほかの提案では `requires_human_approval=false` が通り、保存の処理もその値を使う

いまは Action Gateway も実行の機能も無いので、これがすぐにファイアウォールの操作につながることはありません。

## 5.2　API の返す値と承認

> **実行先：VM 230**

```bash
echo "===== VM230: API RESPONSE AND APPROVAL FLOW AUDIT ====="

cd /opt/ai-defense-manager

venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("app")

for path in sorted((root / "routers").glob("*.py")):
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    print(f"\n--- {path} ---")

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            segment = ast.get_source_segment(source, node) or ""
            if any(term in segment.lower() for term in (
                "analyze_events",
                "save_analysis",
                "proposal",
                "approval",
                "analysis_history",
                "summary",
                "reasoning",
            )):
                print(f"\n### {node.name} (line {node.lineno})")
                print(segment)

print("\n--- ROUTE AND APPROVAL REFERENCES ---")

for path in sorted(root.rglob("*.py")):
    if "__pycache__" in str(path):
        continue

    for number, line in enumerate(
        path.read_text(encoding="utf-8").splitlines(), 1
    ):
        lower = line.lower()
        if any(term in lower for term in (
            "include_router",
            "approval",
            "action_proposals",
            "analysis_runs",
            "get_analysis",
            "list_analysis",
        )):
            print(f"{path}:{number}: {line.strip()[:220]}")

PY

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

```bash
echo "===== VM230: ROUTER FILE AND ENDPOINT INVENTORY ====="

cd /opt/ai-defense-manager

echo
echo "--- Router-related files ---"
find app -maxdepth 4 -type f \
  \( -name '*router*.py' -o -name '*route*.py' -o -name 'api.py' \) \
  -print | sort

echo
echo "--- Router registrations ---"
sed -n '1,180p' app/main.py

echo
echo "--- FastAPI endpoint decorators and handler definitions ---"
grep -RInE \
  '^[[:space:]]*@.*\.(get|post|put|patch|delete)|^[[:space:]]*(async[[:space:]]+)?def[[:space:]]+' \
  app/routers app/api app 2>/dev/null \
  | grep -v '__pycache__' \
  | head -200

echo
echo "--- Router directory listing ---"
ls -la app/routers app/api 2>/dev/null

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

ルーターの実体は `app/api/analysis.py` と `app/api/wazuh.py` でした。

## 5.3　ハンドラーの本体

> **実行先：VM 230**

```bash
echo "===== VM230: ANALYSIS API HANDLER AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- app/api/analysis.py ---"
nl -ba app/api/analysis.py

echo
echo "--- app/api/wazuh.py ---"
nl -ba app/api/wazuh.py

echo
echo "--- API route configuration ---"
grep -RInE \
  'APIRouter|prefix=|response_model=|status_code=|dependencies=|include_in_schema' \
  app/api app/main.py

echo
echo "--- Authentication and authorization references ---"
grep -RInE \
  'HTTPBearer|OAuth2|APIKey|Depends\(|Security\(|authenticate|authorize|middleware|permission' \
  app --include='*.py' \
  | grep -v '__pycache__' || true

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

- `/api/v1/analysis`：LLM の提案を保存したあと、そのまま返す
- `/api/v1/wazuh/analyze`：Wazuh のイベントを取り、LLM で分析し、保存したあと、同じ提案を返す
- どちらも `response_model=AIAnalysisProposal` だが、このスキーマは長さや型を確かめるだけで、秘密の情報は除かない

そこで、保存の直前だけでなく、**LLM の答えを受け取った直後に、提案を伏せ字にする**必要があります。

## 5.4　直し方を決めるための点検

> **実行先：VM 230**

```bash
echo "===== VM230: SANITIZER AND ACTION POLICY DESIGN AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Existing sanitizer ---"
nl -ba app/services/event_sanitizer.py

echo
echo "--- Recommended action definitions ---"
nl -ba app/schemas/analysis_proposal.py

echo
echo "--- Action schema and validation ---"
nl -ba app/schemas/action.py

echo
echo "--- Sanitizer usage throughout application ---"
grep -RInE \
  'sanitize_event_summary|RecommendedAction|requires_human_approval' \
  app --include='*.py' \
  | grep -v '__pycache__'

echo
echo "--- Test tooling inventory ---"
find . -maxdepth 3 -type f \
  \( -name 'pytest.ini' -o -name 'pyproject.toml' \
     -o -name 'conftest.py' -o -name 'test_*.py' \
     -o -name '*_test.py' \) \
  -print | sort

echo
echo "DATABASE_ACCESSED=NO"
echo "OLLAMA_ACCESSED=NO"
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

| 問題 | 内容 |
|---|---|
| LLM の出力の伏せ字 | `summary` は最大2,000文字、`reasoning` は最大4,000文字で、伏せ字にせずに保存・返却している。いまの伏せ字の処理はイベントの入力用で、512文字に切るため、そのままは使えない |
| 承認が要るかどうか | LLM が `requires_human_approval=false` を返せる |

LLM は分析の担当に限り、出力の安全と承認の判断は AI Defense Manager の側で保証する、という方針で、次の第54部で直します。

# おわりに

第53部で、VM 230 の中の分析から保存までの流れを点検しました。

| 項目 | 結果 |
|---|---|
| 入力 | 7項目に絞り、知らない項目は拒む。要約は伏せ字にする。AI に送るのは6項目 |
| 公開 | `127.0.0.1:8000` だけ。DB は `600` |
| 隔離 | systemd で書き込める場所・capabilities・メモリなどを制限 |
| 伏せ字の試験 | 14件・10件すべて合格 |
| 見つかった問題 | LLM の出力を伏せ字にせずに保存・返却している。承認が要るかどうかを LLM が決められる。API に認証が無い |
| 操作の実行 | 機能が無い（提案の保存まで） |

次の第54部では、LLM の出力の伏せ字と、承認の方針を直します。
