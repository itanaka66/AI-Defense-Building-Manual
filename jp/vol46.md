---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第46部　アラートを分類しLLMに渡す項目を決める"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第46部です。第45部で、Wazuh の設定ファイルを修復しました。ここでは、LLM に渡すデータを決めるために、Wazuh のアラートの中身を、**値を表示せずに**数と種類だけで調べます。

1. アラートの数・重大度・ルール・分類のグループを集計する
2. 多いルールの定義を確かめ、Wazuh 自身の検査（`wazuh-analysisd -t`）を行う
3. アラートの JSON にある項目の名前を調べ、LLM に渡してよい項目と、渡してはいけない項目を分ける
4. 渡してよい7項目の型と制約を決め、実際のアラートでメモリの上だけで変換を試す

イベントの本文・IP アドレス・ユーザー名・コマンドは表示しません。ファイルへの書き込み、DB への登録、LLM への送信もしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **pve**：Proxmox のホスト（root）

# 第1章　アラートを集計する

## 1.1　数と重大度

> **実行先：VM 220**

```bash
echo "===== WAZUH ALERT AGGREGATION (SANITIZED) ====="

python3 - <<'PY'
import json
import os
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

counts = Counter()
total = 0
malformed = 0

if not os.path.isfile(path):
    print("ALERT_FILE=NOT_FOUND")
else:
    with open(path, encoding="utf-8", errors="replace") as f:
        for line in f:
            if not line.strip():
                continue
            try:
                obj = json.loads(line)
                level = obj.get("rule", {}).get("level")
                if isinstance(level, int):
                    counts[level] += 1
                    total += 1
                else:
                    malformed += 1
            except Exception:
                malformed += 1

    print(f"ALERT_RECORDS_WITH_LEVEL={total}")
    print(f"RECORDS_WITHOUT_VALID_LEVEL={malformed}")
    print("LEVEL_COUNTS:")
    for level in sorted(counts):
        print(f"  LEVEL_{level}={counts[level]}")

print()
print("RAW_EVENT_CONTENT=NOT_DISPLAYED")
PY

echo
echo "===== LOGCOLLECTOR PID CHECK ====="
ps -p 1876 -o pid,ppid,stat,comm,args

echo
echo "===== ALERT FILE METADATA ====="
stat -c 'SIZE=%s MTIME=%y OWNER=%U:%G MODE=%a' \
  /var/ossec/logs/alerts/alerts.json
```

いまの `alerts.json` には、正しく読めるアラートが **245件** ありました（重大度 Level 3 が228件、Level 7 が17件、読めないものは0件）。これはファイルに残っている件数で、すべてが最近起きたとは限りません。

## 1.2　ルールと分類のグループ

> **実行先：VM 220**

```bash
echo "===== WAZUH RULE CLASSIFICATION SUMMARY ====="

python3 - <<'PY'
import json
from collections import Counter
from datetime import datetime, timezone

path = "/var/ossec/logs/alerts/alerts.json"

rule_ids = Counter()
groups = Counter()
levels = Counter()
timestamps = []

total = 0
invalid = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            rule = obj.get("rule") or {}

            level = rule.get("level")
            if not isinstance(level, int):
                invalid += 1
                continue

            total += 1
            levels[level] += 1

            rid = rule.get("id")
            if rid is not None:
                rule_ids[str(rid)] += 1

            rule_groups = rule.get("groups", [])
            if isinstance(rule_groups, list):
                for group in rule_groups:
                    if isinstance(group, str):
                        groups[group] += 1

            ts = obj.get("timestamp")
            if isinstance(ts, str):
                try:
                    timestamps.append(
                        datetime.fromisoformat(ts.replace("Z", "+00:00"))
                    )
                except ValueError:
                    pass

        except Exception:
            invalid += 1

print(f"VALID_ALERTS={total}")
print(f"INVALID_RECORDS={invalid}")

print("LEVEL_DISTRIBUTION:")
for key, value in sorted(levels.items()):
    print(f"  LEVEL_{key}={value}")

print("TOP_RULE_IDS:")
for key, value in rule_ids.most_common(15):
    print(f"  RULE_ID={key} COUNT={value}")

print("TOP_RULE_GROUPS:")
for key, value in groups.most_common(15):
    print(f"  GROUP={key} COUNT={value}")

if timestamps:
    print("OLDEST_TIMESTAMP=" + min(timestamps).isoformat())
    print("NEWEST_TIMESTAMP=" + max(timestamps).isoformat())

print("EVENT_BODY_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
```

- 245件のうち220件に `pam` のグループが付いている（グループは重ねて数える）
- ルール `5501` と `5502` で合わせて220件
- Level 7 の17件はすべてルール `100103`（グループ `local`・`error`）
- ルール `87203` が6件（グループ `proxmox-ve`）

ルールの ID やグループの名前だけでは、攻撃かどうかはわかりません。

# 第2章　ルールの定義を確かめる

## 2.1　ルールの説明と分類の条件

イベントの本文は読まず、ルールの定義の説明と分類の条件だけを取り出します。

> **実行先：VM 220**

```bash
echo "===== WAZUH RULE DEFINITIONS (METADATA ONLY) ====="

python3 - <<'PY'
import os
import xml.etree.ElementTree as ET
from collections import defaultdict

targets = {"5501", "5502", "100103", "87203", "5715", "5402"}
roots = [
    "/var/ossec/ruleset/rules",
    "/var/ossec/etc/rules",
]

safe_tags = {
    "description",
    "group",
    "if_sid",
    "if_group",
    "if_matched_sid",
    "if_matched_group",
    "if_level",
    "level",
    "frequency",
    "timeframe",
    "same_srcip",
    "same_user",
    "same_location",
    "same_field",
    "different_srcip",
    "different_user",
    "options",
}

found = defaultdict(list)
parse_errors = 0
files_scanned = 0

for base in roots:
    if not os.path.isdir(base):
        continue

    for directory, _, filenames in os.walk(base):
        for filename in filenames:
            if not filename.endswith(".xml"):
                continue

            path = os.path.join(directory, filename)
            files_scanned += 1

            try:
                root = ET.parse(path).getroot()
            except Exception:
                parse_errors += 1
                continue

            for rule in root.iter("rule"):
                rid = rule.get("id")
                if rid not in targets:
                    continue

                metadata = {
                    "file": filename,
                    "id": rid,
                    "attributes": {
                        k: v for k, v in rule.attrib.items()
                        if k in {"id", "level", "overwrite"}
                    },
                    "fields": [],
                }

                for child in rule:
                    if child.tag not in safe_tags:
                        continue

                    value = " ".join("".join(child.itertext()).split())
                    if value:
                        metadata["fields"].append(
                            (child.tag, value[:300])
                        )

                found[rid].append(metadata)

print(f"XML_FILES_SCANNED={files_scanned}")
print(f"XML_PARSE_ERRORS={parse_errors}")

for rid in sorted(targets, key=int):
    print(f"\n===== RULE ID {rid} =====")

    entries = found.get(rid, [])
    if not entries:
        print("DEFINITION=NOT_FOUND_IN_SCANNED_DIRECTORIES")
        continue

    for item in entries:
        print(f"FILE={item['file']}")
        print(f"ATTRIBUTES={item['attributes']}")
        for tag, value in item["fields"]:
            print(f"{tag.upper()}={value}")

print("\nRULE_REGEX_DISPLAYED=NO")
print("EVENT_DATA_DISPLAYED=NO")
print("COMMAND_CONTENT_DISPLAYED=NO")
PY
```

| ルール | 意味 |
|---|---|
| `5501` | PAM のログインのセッションの開始 |
| `5502` | PAM のログインのセッションの終了 |
| `5715` | SSH の認証の成功 |
| `87203` | Proxmox VE の認証の成功 |

## 2.2　ルールのファイルの場所

> **実行先：VM 220**

```bash
echo "===== WAZUH RULE FILE LOCATIONS ====="

python3 - <<'PY'
import os
import re
import xml.etree.ElementTree as ET

targets = {"5402", "100103"}
roots = [
    "/var/ossec/etc",
    "/var/ossec/ruleset/rules",
]

seen = set()
parse_errors = []
matches = []

for base in roots:
    print(f"\nROOT={base} EXISTS={os.path.isdir(base)}")
    if not os.path.isdir(base):
        continue

    for directory, _, files in os.walk(base):
        for name in files:
            if not name.endswith(".xml"):
                continue

            path = os.path.join(directory, name)
            if path in seen:
                continue
            seen.add(path)

            try:
                root = ET.parse(path).getroot()
                for rule in root.iter("rule"):
                    rid = rule.get("id")
                    if rid in targets:
                        matches.append((rid, path, "XML_PARSED"))
            except Exception as e:
                parse_errors.append((path, type(e).__name__))

                # Malformed XML: search only for target rule ID markers.
                # Do not print any rule contents or matching lines.
                try:
                    with open(path, encoding="utf-8", errors="replace") as f:
                        for line_no, line in enumerate(f, 1):
                            for rid in targets:
                                if re.search(
                                    r'<rule\b[^>]*\bid=["\']'
                                    + re.escape(rid)
                                    + r'["\']',
                                    line
                                ):
                                    matches.append(
                                        (rid, path, f"LINE_{line_no}_XML_PARSE_FAILED")
                                    )
                except OSError:
                    pass

print("\n===== TARGET RULE FILE MATCHES =====")
for rid, path, status in sorted(matches):
    print(f"RULE_ID={rid} FILE={path} STATUS={status}")

if not matches:
    print("TARGET_RULE_FILES=NOT_FOUND")

print("\n===== XML PARSE ERROR FILE SUMMARY =====")
print(f"PARSE_ERROR_FILE_COUNT={len(parse_errors)}")
for path, error in parse_errors:
    print(f"FILE={path} ERROR_TYPE={error}")

print("\nRULE_CONTENT_DISPLAYED=NO")
print("EVENT_DATA_DISPLAYED=NO")
PY
```

`100103` は `/var/ossec/etc/rules/local_rules.xml`、`5402` は標準のルールのファイル `0020-syslog_rules.xml` にありました。

Python の標準の XML のパーサーでは27個のルールのファイルが `ParseError` になりますが、Wazuh のルールのファイルは1つのファイルに最上位の要素を複数置く形なので、これだけでは壊れているとは言えません。Wazuh 自身の検査で確かめます。

## 2.3　Wazuh 自身の検査

> **実行先：VM 220**

```bash
echo "===== WAZUH ANALYSISD CONFIG TEST ====="
/var/ossec/bin/wazuh-analysisd -t
RESULT=$?
echo "ANALYSISD_TEST_EXIT_CODE=$RESULT"

echo
echo "===== LOCAL RULE 100103 METADATA ====="
python3 - <<'PY'
import re

path = "/var/ossec/etc/rules/local_rules.xml"
lines = open(path, encoding="utf-8", errors="replace").readlines()

start = None
for i, line in enumerate(lines):
    if re.search(r'<rule\b[^>]*\bid=["\']100103["\']', line):
        start = i
        break

if start is None:
    print("RULE_100103=NOT_FOUND")
else:
    block = "".join(lines[start:start+80])
    match = re.search(r'<rule\b([^>]*)>', block)
    print(f"RULE_LINE={start+1}")
    print(f"ATTRIBUTES={match.group(1) if match else 'NOT_PARSED'}")

    for tag in ("if_sid", "if_group", "if_level", "level",
                "description", "group", "frequency", "timeframe"):
        values = re.findall(
            rf'<{tag}\b[^>]*>(.*?)</{tag}>',
            block,
            flags=re.S
        )
        for value in values:
            value = " ".join(value.split())
            print(f"{tag.upper()}={value[:250]}")

    print("REGEX_AND_MATCH_CONDITIONS=NOT_DISPLAYED")
PY

echo
echo "===== LOCAL RULE FILE XML PARSER DIAGNOSTIC ====="
python3 - <<'PY'
import xml.etree.ElementTree as ET

for path in (
    "/var/ossec/etc/rules/local_rules.xml",
    "/var/ossec/ruleset/rules/0020-syslog_rules.xml",
):
    try:
        ET.parse(path)
        print(f"{path}: PYTHON_XML_PARSE=OK")
    except ET.ParseError as e:
        print(f"{path}: PYTHON_XML_PARSE_ERROR={e}")
PY
```

`wazuh-analysisd -t` は終了コード `0` でした。Wazuh はルールの設定を正しく読めています。

## 2.4　ローカルのルールの定義

> **実行先：VM 220**

```bash
echo "===== EXACT WAZUH RULE METADATA ====="

python3 - <<'PY'
import re

targets = {"100100", "100103", "5402"}
files = {
    "/var/ossec/etc/rules/local_rules.xml",
    "/var/ossec/ruleset/rules/0020-syslog_rules.xml",
}

for path in sorted(files):
    text = open(path, encoding="utf-8", errors="replace").read()

    print(f"\nFILE={path}")

    for rid in sorted(targets):
        pattern = (
            r'<rule\b(?=[^>]*\bid=["\']'
            + re.escape(rid)
            + r'["\'])[^>]*>.*?</rule>'
        )
        matches = list(re.finditer(pattern, text, re.S))

        for index, match in enumerate(matches, 1):
            block = match.group(0)
            opening = re.search(r'<rule\b([^>]*)>', block)
            attrs = opening.group(1) if opening else "UNKNOWN"

            print(f"\nRULE_ID={rid} OCCURRENCE={index}")
            print(f"ATTRIBUTES={attrs}")

            for tag in (
                "if_sid", "if_group", "if_level",
                "level", "description", "group",
                "frequency", "timeframe"
            ):
                values = re.findall(
                    rf'<{tag}\b[^>]*>(.*?)</{tag}>',
                    block,
                    re.S
                )
                for value in values:
                    value = " ".join(value.split())
                    print(f"{tag.upper()}={value[:250]}")

        if not matches:
            print(f"RULE_ID={rid} NOT_FOUND_IN_THIS_FILE")

print("\nREGEX_CONDITIONS=NOT_DISPLAYED")
print("EVENT_CONTENT=NOT_DISPLAYED")
PY
```

| ルール | 件数 | 意味 | 評価 |
|---|---:|---|---|
| 5501 | 112 | PAM のログインのセッションの開始 | ふつうの認証の記録 |
| 5502 | 108 | PAM のログインのセッションの終了 | ふつうの認証の記録 |
| 100103 | 17 | PostgreSQL の ERROR のイベント | 調べる対象 |
| 87203 | 6 | Proxmox VE の認証の成功 | ふつうの認証の記録 |
| 5715 | 1 | SSH の認証の成功 | ふつうの認証の記録 |
| 5402 | 1 | sudo で root の権限を取った | 操作が正しいかを確かめる対象 |

`100100` は Level 0 の「PostgreSQL sanitized JSON event base rule」、`100103` は Level 7 の「PostgreSQL ERROR event detected」です。17件は、CT 109 の伏せ字にした PostgreSQL のイベントを Wazuh が検出したもので、攻撃ではなく、アプリケーションやデータベースのエラーとして扱います。

# 第3章　LLM に渡す項目を決める

## 3.1　アラートの JSON の項目の名前

値は表示せず、項目の名前だけを数えます。

> **実行先：VM 220**

```bash
echo "===== WAZUH ALERT JSON FIELD INVENTORY ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

top = Counter()
nested = Counter()
records = 0
invalid = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue
        try:
            obj = json.loads(line)
            records += 1

            for key, value in obj.items():
                top[key] += 1
                if isinstance(value, dict):
                    for child in value:
                        nested[f"{key}.{child}"] += 1
        except Exception:
            invalid += 1

print(f"RECORDS={records}")
print(f"INVALID_JSON={invalid}")

print("\nTOP_LEVEL_FIELD_NAMES:")
for key, count in sorted(top.items()):
    print(f"  {key}: {count}")

print("\nNESTED_FIELD_NAMES:")
for key, count in sorted(nested.items()):
    print(f"  {key}: {count}")

print("\nFIELD_VALUES_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
```

245件すべてに `full_log` と `data` がありました。`agent.ip`・`agent.name`・`data.dstuser`・`data.srcuser`・`data.command`・`data.pwd` など、LLM にそのまま渡してはいけない情報も入っています。そこで、**アラートの JSON をそのまま LLM に送る方式は使いません**。

| 項目 | 扱い |
|---|---|
| `timestamp` | 渡す（形を確かめてから） |
| `rule.id` | 渡す |
| `rule.level` | 渡す |
| `rule.groups` | 渡す（許可リストで制限） |
| `rule.description` | 渡す（長さと文字を確かめる） |
| `decoder.name` | 渡す（許可リストで制限） |
| `agent.id` | 渡す |
| `agent.ip`・`agent.name` | 除く |
| `full_log` | 必ず除く |
| `data` | まるごと除く |
| `predecoder`・`manager`・`location`・`id` | 原則として除く |

## 3.2　7項目の型と欠け

> **実行先：VM 220**

```bash
echo "===== LLM SAFE-FIELD SCHEMA VALIDATION ====="

python3 - <<'PY'
import json
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

fields = {
    "timestamp": lambda o: o.get("timestamp"),
    "rule.id": lambda o: (o.get("rule") or {}).get("id"),
    "rule.level": lambda o: (o.get("rule") or {}).get("level"),
    "rule.groups": lambda o: (o.get("rule") or {}).get("groups"),
    "rule.description": lambda o: (o.get("rule") or {}).get("description"),
    "decoder.name": lambda o: (o.get("decoder") or {}).get("name"),
    "agent.id": lambda o: (o.get("agent") or {}).get("id"),
}

stats = {
    name: {
        "types": Counter(),
        "missing": 0,
        "max_length": 0,
        "invalid": 0,
    }
    for name in fields
}

records = 0
bad_json = 0

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        try:
            obj = json.loads(line)
            records += 1
        except Exception:
            bad_json += 1
            continue

        for name, getter in fields.items():
            value = getter(obj)
            item = stats[name]

            if value is None:
                item["missing"] += 1
                continue

            item["types"][type(value).__name__] += 1

            if isinstance(value, str):
                item["max_length"] = max(
                    item["max_length"], len(value)
                )
                if len(value) > 512:
                    item["invalid"] += 1
            elif isinstance(value, list):
                if not all(isinstance(x, str) for x in value):
                    item["invalid"] += 1
                else:
                    item["max_length"] = max(
                        item["max_length"],
                        max((len(x) for x in value), default=0)
                    )
            elif name == "rule.level":
                if not isinstance(value, int) or not 0 <= value <= 16:
                    item["invalid"] += 1
            elif name == "rule.id":
                if not isinstance(value, (str, int)):
                    item["invalid"] += 1

print(f"RECORDS={records}")
print(f"INVALID_JSON={bad_json}")

for name, item in stats.items():
    print(f"\nFIELD={name}")
    print(f"  TYPES={dict(item['types'])}")
    print(f"  MISSING={item['missing']}")
    print(f"  MAX_STRING_LENGTH={item['max_length']}")
    print(f"  INVALID_VALUES={item['invalid']}")

print("\nFIELD_VALUES_DISPLAYED=NO")
print("EVENT_CONTENT_DISPLAYED=NO")
print("FULL_LOG_DISPLAYED=NO")
print("ARBITRARY_DATA_DISPLAYED=NO")
PY
```

245件すべてで、7項目が欠けずに、考えた型で入っていました。

## 3.3　7項目の制約

> **実行先：VM 220**

```bash
echo "===== LLM SAFE-FIELD CONSTRAINT VALIDATION ====="

python3 - <<'PY'
import json
import re
from datetime import datetime
from collections import Counter

path = "/var/ossec/logs/alerts/alerts.json"

stats = Counter()
max_lengths = Counter()
max_groups = 0
bad_examples = Counter()

def check_string(value, pattern=None, max_length=None):
    if not isinstance(value, str):
        return False
    if max_length is not None and len(value) > max_length:
        return False
    if any(ord(c) < 32 or ord(c) == 127 for c in value):
        return False
    if pattern and not re.fullmatch(pattern, value):
        return False
    return True

with open(path, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        obj = json.loads(line)
        rule = obj.get("rule") or {}
        decoder = obj.get("decoder") or {}
        agent = obj.get("agent") or {}

        ts = obj.get("timestamp")
        rid = rule.get("id")
        level = rule.get("level")
        groups = rule.get("groups")
        desc = rule.get("description")
        dec = decoder.get("name")
        aid = agent.get("id")

        checks = {
            "timestamp": False,
            "rule.id": check_string(rid, r"[0-9]{1,16}", 16),
            "rule.level": isinstance(level, int) and not isinstance(level, bool) and 0 <= level <= 16,
            "rule.groups": isinstance(groups, list) and all(
                check_string(x, r"[A-Za-z0-9_.-]{1,64}", 64)
                for x in groups
            ),
            "rule.description": check_string(desc, max_length=160),
            "decoder.name": check_string(dec, r"[A-Za-z0-9_.-]{1,64}", 64),
            "agent.id": check_string(aid, r"[0-9]{1,16}", 16),
        }

        if isinstance(ts, str):
            try:
                datetime.fromisoformat(ts.replace("Z", "+00:00"))
                checks["timestamp"] = True
            except ValueError:
                pass

        for name, valid in checks.items():
            stats[name + (".valid" if valid else ".invalid")] += 1

        for name, value in (
            ("rule.id", rid),
            ("rule.description", desc),
            ("decoder.name", dec),
            ("agent.id", aid),
        ):
            if isinstance(value, str):
                max_lengths[name] = max(max_lengths[name], len(value))

        if isinstance(groups, list):
            max_groups = max(max_groups, len(groups))

print("FIELD_VALIDATION_COUNTS:")
for name in (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
):
    print(
        f"{name}: "
        f"valid={stats[name + '.valid']} "
        f"invalid={stats[name + '.invalid']}"
    )

print("\nMAX_STRING_LENGTHS:")
for name, length in sorted(max_lengths.items()):
    print(f"{name}: {length}")

print(f"\nMAX_GROUPS_PER_EVENT={max_groups}")
print("FIELD_VALUES_DISPLAYED=NO")
print("EVENT_CONTENT_DISPLAYED=NO")
PY
```

7項目すべてで、245件のうち245件が制約を満たし、合わない値は0件でした。これで、LLM の入力の許可リスト（v1）を決めます。

| 項目 | 型 | 制約 |
|---|---|---|
| `timestamp` | 文字列 | ISO 8601 の日時 |
| `rule_id` | 文字列 | 数字1〜16桁 |
| `severity` | 整数 | 0〜16 |
| `groups` | 文字列の配列 | 英数字と `_.-`、それぞれ64文字まで |
| `description` | 文字列 | 160文字まで |
| `decoder` | 文字列 | 英数字と `_.-`、64文字まで |
| `agent_id` | 文字列 | 数字1〜16桁 |

大事なのは、**許可した項目のほかは写さない**ことです。`data` や `full_log` を除くだけでなく、知らない項目はすべて捨てます。

## 3.4　変換をメモリの上で試す

実際の245件を、メモリの上だけで変換します。

> **実行先：VM 220**

```bash
echo "===== LLM WHITELIST TRANSFORMATION DRY RUN ====="

python3 - <<'PY'
import json
from collections import Counter

SOURCE = "/var/ossec/logs/alerts/alerts.json"

ALLOWED_KEYS = {
    "timestamp",
    "rule_id",
    "severity",
    "groups",
    "description",
    "decoder",
    "agent_id",
}

FORBIDDEN_KEYS = {
    "full_log",
    "data",
    "predecoder",
    "location",
    "manager",
}

def transform(obj):
    rule = obj.get("rule") or {}
    decoder = obj.get("decoder") or {}
    agent = obj.get("agent") or {}

    return {
        "timestamp": obj.get("timestamp"),
        "rule_id": rule.get("id"),
        "severity": rule.get("level"),
        "groups": rule.get("groups"),
        "description": rule.get("description"),
        "decoder": decoder.get("name"),
        "agent_id": agent.get("id"),
    }

records = 0
transformed = 0
errors = Counter()
total_bytes = 0
max_bytes = 0

with open(SOURCE, encoding="utf-8", errors="replace") as f:
    for line in f:
        if not line.strip():
            continue

        records += 1

        try:
            source = json.loads(line)
            payload = transform(source)

            if set(payload) != ALLOWED_KEYS:
                errors["unexpected_or_missing_keys"] += 1

            if set(payload) & FORBIDDEN_KEYS:
                errors["forbidden_keys_present"] += 1

            encoded = json.dumps(
                payload,
                ensure_ascii=False,
                separators=(",", ":"),
                allow_nan=False,
            ).encode("utf-8")

            # JSON再読込によるシリアライズ検証
            decoded = json.loads(encoded)

            if set(decoded) != ALLOWED_KEYS:
                errors["roundtrip_key_mismatch"] += 1

            total_bytes += len(encoded)
            max_bytes = max(max_bytes, len(encoded))
            transformed += 1

        except Exception:
            errors["transformation_error"] += 1

print(f"SOURCE_RECORDS={records}")
print(f"TRANSFORMED_RECORDS={transformed}")
print(f"TRANSFORMATION_ERRORS={errors['transformation_error']}")
print(f"KEY_SCHEMA_ERRORS={errors['unexpected_or_missing_keys']}")
print(f"FORBIDDEN_KEY_ERRORS={errors['forbidden_keys_present']}")
print(f"ROUNDTRIP_ERRORS={errors['roundtrip_key_mismatch']}")
print(f"TOTAL_SERIALIZED_BYTES={total_bytes}")
print(f"MAX_RECORD_BYTES={max_bytes}")
print("FILE_WRITTEN=NO")
print("DATABASE_WRITTEN=NO")
print("LLM_REQUEST_SENT=NO")
print("PAYLOAD_VALUES_DISPLAYED=NO")
PY
```

| 確かめたこと | 結果 |
|---|---|
| 変換できた件数 | 245件すべて |
| 変換のエラー・キーの構成のエラー | 0件 |
| 禁止した項目の混入 | 0件 |
| JSON の読み直しのエラー | 0件 |
| 変換したあとの合計の大きさ | 46,848 バイト |
| 1件の最大の大きさ | 225 バイト |

LLM に渡すイベントを、小さく決まった形にできることを確かめました。ただし、これはいまの245件での確認で、実際に組み込むときは入力を毎回確かめます。

# 第4章　データの経路

新しいサービスは作らず、いまの環境を使います。考えたデータの経路は次のとおりです。

```text
VM220 Wazuh
    │
    │ alerts.json（生データ・機密項目を含む）
    ▼
専用のホワイトリスト変換境界
    │
    │ 7フィールドの正規化JSONのみ
    ▼
VM230 AI Defense Manager
    │
    ├── ルールベースの事前評価
    │
    ├── Ollama VM101（Gemma 4 12B）
    │       └── 脅威分析・JSON提案のみ
    │
    ▼
決定論的ポリシー検証
    │
    ▼
Action Gateway（許可リスト・TTL・承認）
```

CT 109 の PostgreSQL のフィルターは、PostgreSQL のイベントを伏せ字にする境目として、いまの役割のままにします。Wazuh のアラートの変換と混ぜたり、フィルターを変えたりはしません。

最後に、関係する3台の VM の配置を確かめます。

> **実行先：pve**

```bash
echo "===== VM230 AI DEFENSE MANAGER ====="
qm status 230
qm config 230 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'

echo
echo "===== VM101 OLLAMA ====="
qm status 101
qm config 101 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'

echo
echo "===== VM220 SECURITY CORE ====="
qm status 220
qm config 220 | grep -E '^(name|memory|cores|sockets|net[0-9]+|agent|onboot):'
```

| VM | 役割 | 状態 | vCPU | メモリ | 接続 |
|---|---|---|---:|---:|---|
| 220 | Wazuh（security-core） | 動いている | 8 | 16GB | vmbr0・vmbr1 |
| 230 | AI Defense Manager | 動いている | 4 | 8GB | vmbr0 |
| 101 | Ollama（GPU） | 動いている | 16 | 128GB | vmbr0 |

> **注意：** `qm` は Proxmox のホストのコマンドです。VM 220 の中で実行すると `qm: command not found` になります。プロンプトが `root@pve:~#` になっていることを確かめてから実行します。

# おわりに

第46部で、アラートの中身を値を見ずに調べ、LLM に渡す項目を決めました。

| 項目 | 結果 |
|---|---|
| アラート | 245件（多くは PAM・SSH・Proxmox の認証の記録。Level 7 の17件は PostgreSQL の ERROR） |
| Wazuh の検査 | `wazuh-analysisd -t` が `0` |
| LLM に渡す項目 | 7項目（`timestamp`・`rule_id`・`severity`・`groups`・`description`・`decoder`・`agent_id`）。ほかは捨てる |
| 変換の試験 | 245件すべて成功、禁止した項目の混入は0 |

次の第47部では、VM 230 の AI Defense Manager の既存の実装を調べ、どこに許可リストを組み込むかを決めます。
