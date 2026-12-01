---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第48部　Wazuhのイベントの変換を7項目に絞る"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第48部です。第47部で、AI Defense Manager（VM 230）の既存の実装を調べ、許可リストを入れる場所を決めました。ここでは実際にコードを変えます。

1. 変える前に、対象の5つのファイルを控える
2. テストを動かす環境と、モジュールの読み込みの経路を確かめる
3. 分類を `location`・`decoder.name` から `rule.groups` に変えるために、実際のグループの数を集計する
4. Python の構文の解析（AST）を使って、2つのファイル（`wazuh_relay.py`・`ai_analysis.py`）だけを書き換える
5. 合成したイベントで26件の単体テストを行い、差分を確かめる

Wazuh・Ollama への実際の通信、PostgreSQL・SQLite への書き込み、サービスの再起動はしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 220**：security-core（root）

# 第1章　変える前にファイルを控える

`/var/backups/ai-defense-manager/` に日時ごとのディレクトリを作り、`cp -a` で所有者・権限・時刻を残したまま控え、SHA256 を元のファイルと比べます。

> **実行先：VM 230**

```bash
echo "===== AI DEFENSE MANAGER PRE-CHANGE BACKUP ====="

BACKUP_ROOT="/var/backups/ai-defense-manager"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$STAMP"

echo "--- Create protected backup directory ---"
install -d -m 700 "$BACKUP_ROOT"
install -d -m 700 "$BACKUP_DIR"

echo "BACKUP_DIR=$BACKUP_DIR"

FILES=(
  "app/services/wazuh_relay.py"
  "app/services/event_sanitizer.py"
  "app/services/ai_analysis.py"
  "app/schemas/security_event.py"
  "app/api/wazuh.py"
)

BACKUP_OK=1

for REL in "${FILES[@]}"; do
  SRC="/opt/ai-defense-manager/$REL"
  DST="$BACKUP_DIR/$REL"

  echo
  echo "--- BACKUP: $REL ---"

  if [ ! -f "$SRC" ]; then
    echo "ERROR=SOURCE_NOT_FOUND"
    BACKUP_OK=0
    continue
  fi

  install -d -m 700 "$(dirname "$DST")"

  if cp -a "$SRC" "$DST"; then
    echo "COPY=OK"
  else
    echo "COPY=FAILED"
    BACKUP_OK=0
    continue
  fi

  SRC_HASH="$(sha256sum "$SRC" | awk '{print $1}')"
  DST_HASH="$(sha256sum "$DST" | awk '{print $1}')"

  echo "SOURCE_SHA256=$SRC_HASH"
  echo "BACKUP_SHA256=$DST_HASH"

  if [ "$SRC_HASH" = "$DST_HASH" ] && cmp -s "$SRC" "$DST"; then
    echo "VERIFY=PASS"
  else
    echo "VERIFY=FAILED"
    BACKUP_OK=0
  fi

  stat -c 'BACKUP_OWNER=%U:%G MODE=%a SIZE=%s' "$DST"
done

echo
echo "===== BACKUP RESULT ====="

if [ "$BACKUP_OK" -eq 1 ]; then
  echo "BACKUP_STATUS=SUCCESS"
else
  echo "BACKUP_STATUS=FAILED"
fi

echo "BACKUP_DIR=$BACKUP_DIR"
echo "PRODUCTION_SERVICE_MODIFIED=NO"
echo "APPLICATION_FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
```

5つのファイルすべての控えと SHA256 の照合が成功しました。控えの場所は `/var/backups/ai-defense-manager/20261123-031115` です。`wazuh_relay.py` などの `root:ai-defense`・`640` も残っています。

# 第2章　テストの環境を確かめる

## 2.1　Python とテストの道具

新しいパッケージは入れません。

> **実行先：VM 230**

```bash
echo "===== ISOLATED TEST ENVIRONMENT AUDIT ====="

APP="/opt/ai-defense-manager"
VENV="$APP/venv"

echo "--- Python and test runner ---"
"$VENV/bin/python" --version
"$VENV/bin/python" -m pytest --version 2>&1

echo
echo "--- Required module availability ---"
"$VENV/bin/python" - <<'PY'
import importlib.util

modules = [
    "pytest",
    "pydantic",
    "httpx",
    "fastapi",
    "app",
]

for name in modules:
    try:
        spec = importlib.util.find_spec(name)
        print(f"{name}={'AVAILABLE' if spec else 'NOT_FOUND'}")
    except Exception as exc:
        print(f"{name}=CHECK_ERROR:{type(exc).__name__}")
PY

echo
echo "--- Project test/config metadata ---"
for f in \
  "$APP/pyproject.toml" \
  "$APP/pytest.ini" \
  "$APP/setup.cfg" \
  "$APP/requirements.txt" \
  "$APP/requirements-dev.txt"
do
  if [ -f "$f" ]; then
    stat -c 'FOUND=%n SIZE=%s MODE=%a' "$f"
  else
    echo "NOT_FOUND=$f"
  fi
done

echo
echo "--- Backup integrity summary ---"
find /var/backups/ai-defense-manager/20261123-031115 \
  -type f -printf '%P %s bytes\n' | sort

echo
echo "APPLICATION_FILES_MODIFIED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
```

Python 3.12.3・FastAPI・Pydantic・HTTPX は使えますが、`pytest` は入っていませんでした。`pytest` は入れず、Python の標準の `unittest` を使います。

## 2.2　モジュールの読み込みの経路

> **実行先：VM 230**

```bash
echo "===== APPLICATION IMPORT PATH AUDIT ====="

APP="/opt/ai-defense-manager"
VENV="$APP/venv"

echo "--- Import from project root ---"
cd "$APP" && "$VENV/bin/python" - <<'PY'
import importlib
import sys

print("PYTHON_EXECUTABLE=" + sys.executable)
print("WORKING_DIRECTORY=" + __import__("os").getcwd())

modules = [
    "app",
    "app.main",
    "app.schemas.security_event",
    "app.schemas.analysis_proposal",
    "app.services.event_sanitizer",
    "app.services.wazuh_relay",
    "app.services.ai_analysis",
]

for name in modules:
    try:
        importlib.import_module(name)
        print(f"IMPORT={name}:PASS")
    except Exception as exc:
        print(f"IMPORT={name}:FAIL:{type(exc).__name__}")
PY

echo
echo "--- Systemd application execution context ---"
systemctl show ai-defense-manager.service \
  --property=WorkingDirectory \
  --property=User \
  --property=Group \
  --property=ExecStart \
  --no-pager

echo
echo "--- Standard unittest availability ---"
"$VENV/bin/python" -m unittest --help >/dev/null 2>&1
if [ "$?" -eq 0 ]; then
  echo "UNITTEST=AVAILABLE"
else
  echo "UNITTEST=UNAVAILABLE"
fi

echo
echo "APPLICATION_FILES_MODIFIED=NO"
echo "PACKAGES_INSTALLED=NO"
echo "SERVICE_RESTARTED=NO"
```

`/opt/ai-defense-manager` から既存のモジュールをすべて読み込め、`unittest` も使えました。サービスは `ai-defense` のユーザー・作業ディレクトリ `/opt/ai-defense-manager` で動いているので、テストもこの条件に合わせます。

## 2.3　いまの分類と要約の作り方

> **実行先：VM 230**

```bash
echo "===== EXISTING TRANSFORMATION EXPRESSION AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

def show_assignments(relative, function_name, selected):
    path = root / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    for node in tree.body:
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if node.name != function_name:
            continue

        print(f"\nMODULE={relative} FUNCTION={function_name}")

        for child in ast.walk(node):
            if not isinstance(child, ast.Assign):
                continue

            names = [
                target.id for target in child.targets
                if isinstance(target, ast.Name)
            ]

            for name in names:
                if name not in selected:
                    continue
                try:
                    expression = ast.unparse(child.value)
                except Exception:
                    expression = "UNAVAILABLE"
                print(f"{name} = {expression[:300]}")

            if "category_map" in names and isinstance(child.value, ast.Dict):
                print("CATEGORY_MAP_ENTRIES:")
                for key, value in zip(child.value.keys, child.value.values):
                    try:
                        print(
                            "  "
                            + repr(ast.literal_eval(key))
                            + " -> "
                            + repr(ast.literal_eval(value))
                        )
                    except Exception:
                        print("  NON_LITERAL_ENTRY")

        for child in ast.walk(node):
            if isinstance(child, ast.Return):
                try:
                    expression = ast.unparse(child.value) if child.value else "None"
                except Exception:
                    expression = "UNAVAILABLE"
                print(f"RETURN={expression[:300]}")

show_assignments(
    "services/wazuh_relay.py",
    "_severity",
    {"level"},
)

show_assignments(
    "services/wazuh_relay.py",
    "_convert_alert",
    {
        "timestamp", "level", "rule_id", "description",
        "agent_id", "agent_name", "location", "decoder",
        "observed_at", "raw_category", "category_map",
        "category", "summary",
    },
)

print("\nRAW_ALERT_VALUES_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

いまの分類は `decoder.name` を先に使い、無ければ `location` を使っていました。`location` を除くと、`location` だけで分類されていたイベントが `other` になるおそれがあるので、分類は `rule.groups` を使うように変えます。

# 第3章　分類の設計

## 3.1　実際のグループを集計する

Wazuh の `alerts.json` は `wazuh:wazuh`・`640` なので、VM 220 の **root** で実行します（一般のユーザーでは `PermissionError` になります）。値は表示しません。

> **実行先：VM 220**

```bash
echo "===== WAZUH CATEGORY MAPPING AGGREGATION ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

groups_count = Counter()
decoders = Counter()
locations = Counter()
missing_groups = 0
invalid_records = 0
records = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            alert = json.loads(line)
            records += 1
        except Exception:
            invalid_records += 1
            continue

        rule = alert.get("rule")
        if not isinstance(rule, dict):
            rule = {}

        groups = rule.get("groups")
        if isinstance(groups, list):
            for group in groups:
                if isinstance(group, str):
                    groups_count[group.strip().lower()] += 1
        else:
            missing_groups += 1

        decoder = alert.get("decoder")
        if isinstance(decoder, dict):
            name = decoder.get("name")
            if isinstance(name, str):
                decoders[name.strip().lower()] += 1

        location = alert.get("location")
        if isinstance(location, str):
            locations[location.strip().lower()] += 1

print(f"VALID_JSON_RECORDS={records}")
print(f"INVALID_JSON_RECORDS={invalid_records}")
print(f"RECORDS_WITHOUT_GROUPS={missing_groups}")

print("\n--- RULE GROUP COUNTS ---")
for name, count in groups_count.most_common():
    print(f"{name}: {count}")

print("\n--- DECODER NAME COUNTS ---")
for name, count in decoders.most_common():
    print(f"{name}: {count}")

print("\n--- LOCATION COUNTS (NAMES ONLY) ---")
for name, count in locations.most_common(30):
    print(f"{name}: {count}")

print("\nRAW_EVENT_CONTENT_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

| 項目 | 件数 |
|---|---:|
| 正しい JSON | 268 |
| 正しくない JSON | 0 |
| `rule.groups` が無い | 0 |
| `pam` | 228 |
| `proxmox-ve` | 16 |
| `sshd` | 1 |
| `sudo` | 3 |
| `postgresql` | 34 |
| `authentication_failed` | 4 |

グループは重ねて数えるので、合計はイベントの数と合いません。

## 3.2　分類とスキーマの互換性

> **実行先：VM 230**

```bash
echo "===== CATEGORY AND SCHEMA COMPATIBILITY AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "schemas/security_event.py": [
        "SecurityEvent",
        "event_category",
        "source",
    ],
    "services/wazuh_relay.py": [
        "_convert_alert",
        "category_map",
        "raw_category",
        "event_category",
    ],
    "services/ai_analysis.py": [
        "analyze_events",
        "event_category",
    ],
}

for relative, terms in targets.items():
    path = root / relative
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.ClassDef) and node.name == "SecurityEvent":
            print("CLASS=SecurityEvent")
            for item in node.body:
                if isinstance(item, (ast.Assign, ast.AnnAssign)):
                    names = []
                    if isinstance(item, ast.Assign):
                        names = [
                            t.id for t in item.targets
                            if isinstance(t, ast.Name)
                        ]
                    elif isinstance(item.target, ast.Name):
                        names = [item.target.id]

                    if any(term in names for term in terms):
                        print(ast.unparse(item)[:500])

        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in terms:
                print(f"\nFUNCTION={node.name}")
                print(ast.unparse(node)[:5000])

    for term in terms:
        if term == "event_category":
            print("EVENT_CATEGORY_LITERAL_OCCURRENCES:")
            for lineno, line in enumerate(source.splitlines(), 1):
                if "event_category" in line:
                    print(f"  LINE={lineno}: {line.strip()[:200]}")

print("\nSOURCE_EVENT_CONTENT_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

`event_category` は1〜64文字の文字列なので、分類を足しても Pydantic のスキーマは変えずに済みます。決めた分類は次のとおりです。複数の具体的なグループがあるときは、上の行を優先します。

| 優先 | Wazuh の `rule.groups` | 分類 |
|---:|---|---|
| 1 | `pvedaemon`・`proxmox-ve` | `virtualization_management` |
| 2 | `pam`・`authentication_success`・`authentication_failed` | `authentication` |
| 3 | `sshd` | `remote_access` |
| 4 | `sudo` | `privilege_escalation` |
| 5 | `useradd`・`open-userdel` | `account_management` |
| 6 | `postgresql` | `database` |
| 7 | その他 | `other` |

`syslog`・`local`・`error`・`access_control` のような一般的なグループだけでは、具体的な分類にしません。

## 3.3　入力の境目

> **実行先：VM 230**

```bash
echo "===== SECURITY EVENT INPUT AND AI BOUNDARY AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "schemas/security_event.py",
    "schemas/analysis.py",
    "schemas/analysis_proposal.py",
    "api/analysis.py",
    "api/wazuh.py",
    "services/ai_analysis.py",
]

for relative in targets:
    path = root / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.ClassDef):
            if node.name in {
                "SecurityEvent",
                "AIAnalysisRequest",
                "AIAnalysisProposal",
            }:
                print(ast.unparse(node)[:6500])

        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in {
                "create_analysis",
                "analyze_wazuh_events",
                "get_wazuh_events",
                "analyze_events",
            }:
                print(ast.unparse(node)[:6500])

print("\nCONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
```

`SecurityEvent` と `AIAnalysisRequest` は `extra='forbid'`（知らない項目を拒む）になっていて、よい作りです。ただし `/api/v1/analysis` は Wazuh 専用ではなく、Prometheus などからの入力も受けます。そこで、

- **Wazuh に固有の制約は、Wazuh の取得（`wazuh_relay.py`）で行う**
- **AI に送るところでは、すべてのイベントに共通の、許可した項目だけを送る方式にする**

ことにします。

# 第4章　2つのファイルを書き換える

## 4.1　変える前の最後の確認

> **実行先：VM 230**

```bash
echo "===== PRE-IMPLEMENTATION SOURCE AND BACKUP AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import hashlib
from pathlib import Path

app = Path("/opt/ai-defense-manager/app")
backup = Path("/var/backups/ai-defense-manager/20261123-031115")

targets = {
    "services/wazuh_relay.py": [
        "_severity",
        "_convert_alert",
        "fetch_wazuh_events",
    ],
    "services/event_sanitizer.py": [
        "sanitize_event_summary",
        "redact_ip",
    ],
    "services/ai_analysis.py": [
        "analyze_events",
    ],
}

for relative, functions in targets.items():
    source_path = app / relative
    backup_path = backup / "app" / relative

    print(f"\n===== {relative} =====")
    print(f"SOURCE_EXISTS={source_path.is_file()}")
    print(f"BACKUP_EXISTS={backup_path.is_file()}")

    if not source_path.is_file() or not backup_path.is_file():
        print("AUDIT=FAILED")
        continue

    source_hash = hashlib.sha256(source_path.read_bytes()).hexdigest()
    backup_hash = hashlib.sha256(backup_path.read_bytes()).hexdigest()

    print(f"BACKUP_HASH_MATCH={source_hash == backup_hash}")
    print(f"SOURCE_SHA256={source_hash}")

    tree = ast.parse(source_path.read_text(encoding="utf-8"))

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in functions:
                print(f"\n--- FUNCTION {node.name} ---")
                print(ast.unparse(node))

    print("\n--- IMPORTS ---")
    for node in tree.body:
        if isinstance(node, (ast.Import, ast.ImportFrom)):
            print(ast.unparse(node))

print("\nSERVICE_STATE=NOT_CHANGED")
print("DATABASE_ACCESSED=NO")
print("NETWORK_REQUESTS=NO")
print("FILES_MODIFIED=NO")
PY
```

3つのファイルの SHA256 は控えと一致しました。

## 4.2　関数の定義を読む

`analyze_events` の定義は複数の行に分かれていて、1行の文字列で探す置き換えでは見つかりません。実際の定義と、AI に送る部分を読みます。

> **実行先：VM 230**

```bash
echo "===== AI ANALYSIS FUNCTION SIGNATURES ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

targets = [
    Path("app/services/ai_analysis.py"),
    Path("app/services/wazuh_relay.py"),
]

for path in targets:
    print(f"\n--- {path} ---")
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in {
                "analyze_events",
                "_convert_alert",
                "_build_event_payload",
            }:
                print(
                    f"FUNCTION={node.name} "
                    f"LINE={node.lineno} "
                    f"ASYNC={isinstance(node, ast.AsyncFunctionDef)}"
                )
                print(ast.get_source_segment(source, node).splitlines()[0])

    lines = source.splitlines()
    if path.name == "ai_analysis.py":
        print("\n--- AI payload construction context ---")
        for i, line in enumerate(lines, 1):
            if (
                "'events':" in line
                or '"events":' in line
                or "sanitize_event_summary" in line
                or "messages" in line
            ):
                start = max(1, i - 3)
                end = min(len(lines), i + 3)
                print(f"[lines {start}-{end}]")
                for n in range(start, end + 1):
                    print(f"{n}: {lines[n-1]}")
    else:
        print("\n--- Wazuh conversion function context ---")
        for i, line in enumerate(lines, 1):
            if line.startswith("def _convert_alert"):
                start = i
                end = min(len(lines), i + 65)
                for n in range(start, end + 1):
                    print(f"{n}: {lines[n-1]}")
                break
PY

echo
echo "===== FILE HASHES (VERIFY NO CHANGES) ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

```bash
echo "===== AI ANALYSIS SOURCE ====="
cd /opt/ai-defense-manager

nl -ba app/services/ai_analysis.py | sed -n '1,125p'

echo
echo "===== WAZUH RELAY IMPORTS AND CONVERSION ====="
nl -ba app/services/wazuh_relay.py | sed -n '1,110p'

echo
echo "===== AI ANALYSIS ERROR DEFINITION ====="
grep -R -n -E 'class AIAnalysisError|AIAnalysisError' app/services/ai_analysis.py app/

echo
echo "===== ORIGINAL BACKUP HASH COMPARISON ====="
sha256sum \
  app/services/wazuh_relay.py \
  /var/backups/ai-defense-manager/20261123-031115/app/services/wazuh_relay.py \
  app/services/ai_analysis.py \
  /var/backups/ai-defense-manager/20261123-031115/app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

## 4.3　AST で書き換える

正規表現による広い置き換えはやめ、Python の構文の解析の結果を使って、関数の本体と、イベントの一覧を作る部分だけを置き換えます。2つのファイルの変更の案を**両方とも構文の検査に通してから書き込みます**。API・スキーマ・伏せ字の処理（`event_sanitizer.py`）は変えません。

> **実行先：VM 230**

```bash
echo "===== AST-BASED WAZUH NORMALIZATION IMPLEMENTATION ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import hashlib
import re
from pathlib import Path

root = Path("/opt/ai-defense-manager")
backup = Path("/var/backups/ai-defense-manager/20261123-031115")

expected = {
    "app/services/wazuh_relay.py":
        "599b63978b10745223da8a9c7ce44e39003c864146facfbe518a170e764febcd",
    "app/services/event_sanitizer.py":
        "ecc8a9d46e75c833a0f478901518bb818fe05cdf1710f7d95bc33623f63fb7b4",
    "app/services/ai_analysis.py":
        "e5c83f063c0a23b8c99521571909dc90b77eea9d94108fa3ac7bd04ec79939bc",
}

for relative, expected_hash in expected.items():
    current_hash = hashlib.sha256((root / relative).read_bytes()).hexdigest()
    backup_hash = hashlib.sha256((backup / relative).read_bytes()).hexdigest()
    if current_hash != expected_hash or backup_hash != expected_hash:
        raise RuntimeError(f"Precondition failed: {relative}")

print("BACKUP_INTEGRITY=PASS")


def line_offset(source, line_number, column=0):
    lines = source.splitlines(keepends=True)
    return sum(len(line) for line in lines[:line_number - 1]) + column


# ------------------------------------------------------------
# Prepare Wazuh relay replacement using AST function boundaries.
# ------------------------------------------------------------
relay_path = root / "app/services/wazuh_relay.py"
relay_source = relay_path.read_text(encoding="utf-8")
relay_tree = ast.parse(relay_source)

relay_functions = [
    node for node in relay_tree.body
    if isinstance(node, ast.FunctionDef) and node.name == "_convert_alert"
]
if len(relay_functions) != 1:
    raise RuntimeError(
        f"Expected one top-level _convert_alert, found {len(relay_functions)}"
    )

new_relay_function = '''def _convert_alert(alert: dict) -> SecurityEvent:
    """Convert only the seven approved normalized Wazuh fields."""
    import re

    if not isinstance(alert, dict):
        raise ValueError("Alert must be an object")

    timestamp = alert.get("timestamp")
    level = alert.get("rule.level")
    rule_id = alert.get("rule.id")
    description = alert.get("rule.description")
    groups = alert.get("rule.groups")
    agent_id = alert.get("agent.id")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
        raise ValueError("Invalid alert timestamp")

    if isinstance(level, bool) or not isinstance(level, int) or not 0 <= level <= 16:
        raise ValueError("Invalid Wazuh rule level")

    observed_at = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
    if observed_at.tzinfo is None or observed_at.utcoffset() is None:
        raise ValueError("Alert timestamp must include a timezone")

    if rule_id is not None:
        if not isinstance(rule_id, str) or not re.fullmatch(r"[0-9]{1,16}", rule_id):
            raise ValueError("Invalid rule ID")

    if description is not None:
        if not isinstance(description, str) or len(description) > 512:
            raise ValueError("Invalid rule description")

    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if not isinstance(groups, list) or len(groups) > 32:
        raise ValueError("Invalid Wazuh rule groups")

    normalized_groups = set()
    for group in groups:
        if not isinstance(group, str):
            raise ValueError("Invalid Wazuh rule group")
        normalized = group.strip().lower()
        if not normalized or len(normalized) > 64:
            raise ValueError("Invalid Wazuh rule group")
        if not re.fullmatch(r"[a-z0-9_-]+", normalized):
            raise ValueError("Invalid Wazuh rule group")
        normalized_groups.add(normalized)

    category_rules = (
        ({"pvedaemon", "proxmox-ve"}, "virtualization_management"),
        ({"pam", "authentication_success", "authentication_failed"}, "authentication"),
        ({"sshd"}, "remote_access"),
        ({"sudo"}, "privilege_escalation"),
        ({"useradd", "open-userdel"}, "account_management"),
        ({"postgresql"}, "database"),
    )

    category = "other"
    for group_names, mapped_category in category_rules:
        if normalized_groups.intersection(group_names):
            category = mapped_category
            break

    summary = (description or "Wazuh security alert")[:512]

    return SecurityEvent(
        source="wazuh",
        observed_at=observed_at,
        severity=_severity(level),
        rule_id=rule_id,
        rule_description=description[:512] if description else None,
        agent_id=agent_id,
        event_category=category,
        event_summary=summary,
    )
'''

relay_node = relay_functions[0]
relay_start = line_offset(relay_source, relay_node.lineno)
relay_end = line_offset(relay_source, relay_node.end_lineno + 1) if relay_node.end_lineno < len(relay_source.splitlines()) else len(relay_source)
relay_new = relay_source[:relay_start] + new_relay_function + "\n\n" + relay_source[relay_end:]
ast.parse(relay_new)
print("WAZUH_RELAY_TRANSFORM=PASS")


# ------------------------------------------------------------
# Prepare AI payload helper and replace only the event list.
# ------------------------------------------------------------
ai_path = root / "app/services/ai_analysis.py"
ai_source = ai_path.read_text(encoding="utf-8")
ai_tree = ast.parse(ai_source)

if "_ALLOWED_WAZUH_CATEGORIES" in ai_source or "_build_event_payload" in ai_source:
    raise RuntimeError("AI payload helper already exists; refusing duplicate edit")

analyze_functions = [
    node for node in ai_tree.body
    if isinstance(node, ast.AsyncFunctionDef) and node.name == "analyze_events"
]
if len(analyze_functions) != 1:
    raise RuntimeError(
        f"Expected one top-level async analyze_events, found {len(analyze_functions)}"
    )

helper = '''_ALLOWED_WAZUH_CATEGORIES = frozenset({
    "virtualization_management",
    "authentication",
    "remote_access",
    "privilege_escalation",
    "account_management",
    "database",
    "other",
})


def _build_event_payload(event) -> dict:
    """Build an explicit LLM allowlist payload from a validated event."""
    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")
        if (
            event.agent_name is not None
            or event.source_ip is not None
            or event.destination_ip is not None
        ):
            raise AIAnalysisError(
                "Wazuh event contains prohibited identity or IP fields"
            )

    return {
        "event_id": str(event.event_id),
        "observed_at": event.observed_at.isoformat(),
        "severity": event.severity,
        "rule_id": event.rule_id,
        "event_category": event.event_category,
        "event_summary": sanitize_event_summary(event.event_summary),
    }


'''

analyze_node = analyze_functions[0]
ai_insert_at = line_offset(ai_source, analyze_node.lineno)
ai_new = ai_source[:ai_insert_at] + helper + ai_source[ai_insert_at:]
ai_tree_new = ast.parse(ai_new)

# Find the exact list comprehension that builds the LLM event objects.
event_list_comprehensions = []
for node in ast.walk(ai_tree_new):
    if not isinstance(node, ast.ListComp) or not isinstance(node.elt, ast.Dict):
        continue
    keys = {
        key.value for key in node.elt.keys
        if isinstance(key, ast.Constant) and isinstance(key.value, str)
    }
    if {
        "event_id", "observed_at", "severity",
        "rule_id", "event_category", "event_summary"
    }.issubset(keys):
        event_list_comprehensions.append(node)

if len(event_list_comprehensions) != 1:
    raise RuntimeError(
        "Expected one six-field AI event payload list, found "
        f"{len(event_list_comprehensions)}"
    )

event_node = event_list_comprehensions[0]
ai_start = line_offset(ai_new, event_node.lineno, event_node.col_offset)
ai_end = line_offset(ai_new, event_node.end_lineno, event_node.end_col_offset)
ai_new = ai_new[:ai_start] + "[_build_event_payload(event) for event in request.events]" + ai_new[ai_end:]

ast.parse(ai_new)
print("AI_ANALYSIS_TRANSFORM=PASS")


# Both prepared files are now syntax-checked. Write only the two approved files.
relay_path.write_text(relay_new, encoding="utf-8")
print("WAZUH_RELAY_UPDATED=YES")

ai_path.write_text(ai_new, encoding="utf-8")
print("AI_ANALYSIS_UPDATED=YES")

print("EVENT_SANITIZER_CHANGED=NO")
print("SCHEMAS_CHANGED=NO")
print("API_ROUTES_CHANGED=NO")
PY

echo
echo "===== POST-EDIT SYNTAX CHECK ====="
venv/bin/python - <<'PY'
import ast
from pathlib import Path

for relative in (
    "app/services/wazuh_relay.py",
    "app/services/ai_analysis.py",
    "app/services/event_sanitizer.py",
):
    ast.parse(Path(relative).read_text(encoding="utf-8"))
    print(f"SYNTAX={relative}:PASS")
PY

echo
echo "===== RESULTING FILE HASHES ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

> **注意：** このスクリプトは、控えのディレクトリと、3つのファイルの変える前の SHA256（構築したときの値）を確かめてから書き換えます。値が合わないときは何も書かずに止まります。自分の環境で使うときは、第1章で控えたときの値に合わせてください。

| ファイル | 変えたこと |
|---|---|
| `wazuh_relay.py` | 7項目の入力を確かめる。`rule.groups` で分類する。`agent.name`・`location`・`decoder.name` を使わない |
| `ai_analysis.py` | AI に送る内容を6項目だけで組み立てる（`_build_event_payload()`）。Wazuh のイベントの分類と禁止した項目を確かめる |
| `event_sanitizer.py` | 変えていない |

構文の検査はすべて合格し、サービスの再起動・通信・DB への接続はしていません。

# 第5章　合成したイベントで試す

## 5.1　26件の単体テスト

実際の Wazuh のイベントの取得、LLM の呼び出し、DB への書き込みはしません。

> **実行先：VM 230**

```bash
echo "===== SYNTHETIC WAZUH NORMALIZATION TESTS ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import unittest
from datetime import datetime, timezone

from app.services.wazuh_relay import _convert_alert
from app.services.ai_analysis import (
    AIAnalysisError,
    _build_event_payload,
)
from app.schemas.security_event import SecurityEvent
from app.services.event_sanitizer import sanitize_event_summary


BASE_ALERT = {
    "timestamp": "2026-11-23T12:00:00+09:00",
    "rule.id": "100103",
    "rule.level": 7,
    "rule.groups": ["postgresql", "error"],
    "rule.description": "PostgreSQL ERROR event detected",
    "decoder.name": "json",
    "agent.id": "001",
}


class WazuhNormalizationTests(unittest.TestCase):

    def test_postgresql_category(self):
        event = _convert_alert(BASE_ALERT)
        self.assertEqual(event.event_category, "database")

    def test_virtualization_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["syslog", "proxmox-ve"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "virtualization_management",
        )

    def test_authentication_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["authentication_failed"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "authentication",
        )

    def test_remote_access_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["sshd"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "remote_access",
        )

    def test_privilege_escalation_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["sudo"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "privilege_escalation",
        )

    def test_account_management_category(self):
        alert = {**BASE_ALERT, "rule.groups": ["useradd"]}
        self.assertEqual(
            _convert_alert(alert).event_category,
            "account_management",
        )

    def test_category_precedence(self):
        alert = {
            **BASE_ALERT,
            "rule.groups": ["sudo", "pam", "postgresql"],
        }
        self.assertEqual(
            _convert_alert(alert).event_category,
            "authentication",
        )

    def test_generic_groups_fallback(self):
        alert = {
            **BASE_ALERT,
            "rule.groups": ["syslog", "local", "error", "access_control"],
        }
        self.assertEqual(_convert_alert(alert).event_category, "other")

    def test_missing_groups_rejected(self):
        alert = dict(BASE_ALERT)
        del alert["rule.groups"]
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_non_list_groups_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": "postgresql"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_too_many_groups_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["syslog"] * 33}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_malformed_group_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["postgresql;sudo"]}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_non_string_group_rejected(self):
        alert = {**BASE_ALERT, "rule.groups": ["postgresql", 7]}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_timestamp_rejected(self):
        alert = {**BASE_ALERT, "timestamp": "not-a-timestamp"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_timezone_required(self):
        alert = {**BASE_ALERT, "timestamp": "2026-11-23T12:00:00"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_boolean_level_rejected(self):
        alert = {**BASE_ALERT, "rule.level": True}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_out_of_range_level_rejected(self):
        alert = {**BASE_ALERT, "rule.level": 17}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_rule_id_rejected(self):
        alert = {**BASE_ALERT, "rule.id": "100;103"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_invalid_agent_id_rejected(self):
        alert = {**BASE_ALERT, "agent.id": "../001"}
        with self.assertRaises(ValueError):
            _convert_alert(alert)

    def test_hostile_extra_fields_ignored(self):
        alert = {
            **BASE_ALERT,
            "agent.name": "hostile-agent-name",
            "location": "/private/path",
            "full_log": "synthetic raw log",
            "data": {"command": "synthetic command"},
            "predecoder": {"hostname": "synthetic-host"},
            "agent.ip": "203.0.113.77",
        }
        event = _convert_alert(alert)
        self.assertEqual(event.agent_id, "001")
        self.assertIsNone(event.agent_name)
        self.assertIsNone(event.source_ip)
        self.assertIsNone(event.destination_ip)

    def test_ai_payload_exact_allowlist(self):
        event = _convert_alert(BASE_ALERT)
        payload = _build_event_payload(event)
        self.assertEqual(
            set(payload),
            {
                "event_id",
                "observed_at",
                "severity",
                "rule_id",
                "event_category",
                "event_summary",
            },
        )

    def test_ai_rejects_unknown_wazuh_category(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="unexpected_category",
            event_summary="Synthetic event",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_ai_rejects_wazuh_agent_name(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="authentication",
            event_summary="Synthetic event",
            agent_name="synthetic-agent",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_ai_rejects_wazuh_source_ip(self):
        event = SecurityEvent(
            source="wazuh",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="authentication",
            event_summary="Synthetic event",
            source_ip="203.0.113.77",
        )
        with self.assertRaises(AIAnalysisError):
            _build_event_payload(event)

    def test_non_wazuh_category_remains_unrestricted(self):
        event = SecurityEvent(
            source="prometheus",
            observed_at=datetime.now(timezone.utc),
            severity="low",
            event_category="custom_prometheus_category",
            event_summary="Synthetic monitoring event",
        )
        payload = _build_event_payload(event)
        self.assertEqual(
            payload["event_category"],
            "custom_prometheus_category",
        )

    def test_sanitizer_redacts_synthetic_secret_and_ip(self):
        original = (
            "Synthetic alert from 203.0.113.77 "
            "password=SuperSecret123"
        )
        sanitized = sanitize_event_summary(original)
        self.assertNotIn("203.0.113.77", sanitized)
        self.assertNotIn("SuperSecret123", sanitized)


suite = unittest.defaultTestLoader.loadTestsFromTestCase(
    WazuhNormalizationTests
)
result = unittest.TextTestRunner(verbosity=2).run(suite)

print()
print(f"TESTS_RUN={result.testsRun}")
print(f"TEST_FAILURES={len(result.failures)}")
print(f"TEST_ERRORS={len(result.errors)}")

if not result.wasSuccessful():
    print("SYNTHETIC_TEST_RESULT=FAIL")
else:
    print("SYNTHETIC_TEST_RESULT=PASS")
PY

echo
echo "===== POST-TEST FILE HASHES ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

**26件すべて合格**（失敗・エラーは0件）でした。

- 6つの具体的な分類と、その優先の順
- 一般的なグループは `other` になる
- 正しくない時刻・タイムゾーン・重大度・ID・グループを拒む
- `agent.name`・IP・`full_log`・`data` などの余分な項目を無視する
- AI に送る内容が、許可した6項目だけになる
- Wazuh のイベントの正しくない分類・禁止した項目を拒む
- ほかの入力元の分類の制約は変わっていない
- 合成した IP・パスワードが伏せ字になる

3つのファイルの SHA256 は、テストの前後で同じでした。

## 5.2　差分を確かめる

> **実行先：VM 230**

```bash
echo "===== FINAL SOURCE DIFF REVIEW ====="
cd /opt/ai-defense-manager

echo
echo "--- WAZUH RELAY DIFF ---"
diff -u \
  /var/backups/ai-defense-manager/20261123-031115/app/services/wazuh_relay.py \
  app/services/wazuh_relay.py
echo "WAZUH_DIFF_EXIT=$?"

echo
echo "--- AI ANALYSIS DIFF ---"
diff -u \
  /var/backups/ai-defense-manager/20261123-031115/app/services/ai_analysis.py \
  app/services/ai_analysis.py
echo "AI_ANALYSIS_DIFF_EXIT=$?"

echo
echo "--- SANITIZER UNCHANGED CHECK ---"
cmp -s \
  /var/backups/ai-defense-manager/20261123-031115/app/services/event_sanitizer.py \
  app/services/event_sanitizer.py
echo "SANITIZER_UNCHANGED=$?"

echo
echo "===== IMPORT AND CALL-SITE CHECK ====="
venv/bin/python - <<'PY'
import ast
import importlib

modules = (
    "app.services.wazuh_relay",
    "app.services.ai_analysis",
)

for name in modules:
    importlib.import_module(name)
    print(f"IMPORT={name}:PASS")

from pathlib import Path

source = Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
tree = ast.parse(source)

calls = []
for node in ast.walk(tree):
    if isinstance(node, ast.Call):
        if isinstance(node.func, ast.Name) and node.func.id == "_build_event_payload":
            calls.append(node)

print(f"AI_PAYLOAD_HELPER_CALLS={len(calls)}")
if len(calls) != 1:
    raise RuntimeError("Expected exactly one AI payload helper call")

print("IMPORT_AND_CALLSITE=PASS")
PY

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

`wazuh_relay.py` と `ai_analysis.py` の差分は意図した範囲で、`event_sanitizer.py` は控えと完全に一致しました。`_build_event_payload()` を呼ぶところは1か所です。`diff` の終了コード `1` は差分があることを表し、エラーではありません。

## 5.3　Relay から受け取る形

> **実行先：VM 230**

```bash
echo "===== WAZUH RELAY INPUT SHAPE AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- fetch_wazuh_events implementation ---"
nl -ba app/services/wazuh_relay.py | sed -n '88,230p'

echo
echo "--- Wazuh API response extraction and conversion call sites ---"
grep -R -n -E 'affected_items|_convert_alert|fetch_wazuh_events|rule\.groups|rule\.level' \
  app --include='*.py' \
  --exclude-dir='__pycache__'

echo
echo "--- Relay configuration field names only ---"
grep -n -E 'wazuh_relay|wazuh_api' app/core/config.py

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

`fetch_wazuh_events()` は Relay の `GET /v1/alerts` にアクセスし、JSON の `alerts` の配列の各要素を `_convert_alert()` に渡します。各要素は、次のような**ドットで区切った平らな形**です。

```json
{
  "timestamp": "2026-11-23T04:00:00+09:00",
  "rule.id": "100103",
  "rule.level": 7,
  "rule.groups": ["postgresql", "error"],
  "rule.description": "PostgreSQL ERROR event detected",
  "decoder.name": "json",
  "agent.id": "001"
}
```

新しい `_convert_alert()` は `rule.groups` を必須にしています。Relay がこの項目を返しているかを、次の第49部で確かめます。

# おわりに

第48部で、Wazuh のイベントの変換を7項目に絞り、AI に送る内容を6項目に固定しました。

| 項目 | 結果 |
|---|---|
| 控え | `/var/backups/ai-defense-manager/20261123-031115`（5つ、SHA256 一致） |
| 分類 | `rule.groups` を使う7分類（優先の順あり） |
| 変えたファイル | `wazuh_relay.py`・`ai_analysis.py`（AST で書き換え、構文の検査に合格） |
| 単体テスト | 26件すべて合格 |
| サービス | 再起動していない（まだ古いコードで動いている） |

次の第49部では、VM 220 の Relay が `rule.groups` を返すように直します。
