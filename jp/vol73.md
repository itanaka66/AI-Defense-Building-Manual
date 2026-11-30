---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第73部　拒否した操作の試験と送信元の IP の受け渡し"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第73部です。第72部で、防御の判断を分析の統括に組み込み、API から返すようにしました。ここでは次のことを行います。

1. 拒否した操作に IP アドレスや TTL が入っていても、承認待ちや実行できる状態にならないことをテストで確かめる
2. Wazuh のアラートの `agent.name`（エージェントの名前）・`data.srcip`（送信元の IP）・`data.dstip`（宛先の IP）を、Relay（VM 220）から AI Defense Manager（VM 230）の `SecurityEvent` まで渡す
3. Relay を再起動して新しい項目を反映し、VM 230 から実際に取得してみる

IP アドレスなどを `SecurityEvent` に持たせても、LLM に渡す項目は第48部・第54部で決めた許可リストのままです（LLM には渡しません）。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **VM 220**：security-core（root）

# 第1章　拒否した操作のテスト

## 1.1　今のテストの作り

> **実行先：VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== TEST FILE: FIXTURES AND REJECTION TESTS ====="
sed -n '1,210p' tests/test_analysis_history_policy.py

echo
echo "===== TEST FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py
```

## 1.2　テストを足す

拒否した提案に、テスト用の IP アドレス `203.0.113.10` と TTL `300` 秒を入れ、履歴に値が残っても、提案の状態と承認の判定がどちらも `rejected` のままであることを確かめます。変えるのは `tests/test_analysis_history_policy.py` だけです。

> **実行先：VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== ADD REJECTED ACTION METADATA TEST ====="
"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path

path = Path("tests/test_analysis_history_policy.py")
source = path.read_text()

anchor = '\n\nif __name__ == "__main__":\n'
assert source.count(anchor) == 1, "Expected insertion point not found uniquely"

test = '''

    def test_rejected_action_metadata_never_becomes_executable(self):
        self.proposal.target_ip = "203.0.113.10"
        self.proposal.ttl_seconds = 300
        decision = DefensePolicyDecision(
            allowed=False,
            reason="Policy rejected this action",
            action_proposal=None,
        )

        with patch(
            "app.services.analysis_history._connection",
            self.connection_context,
        ):
            save_analysis(self.request, self.proposal, decision)

        proposal = self.rows("action_proposals")[0]
        approval = self.rows("action_approvals")[0]

        self.assertEqual(proposal["target_ip"], "203.0.113.10")
        self.assertEqual(proposal["ttl_seconds"], 300)
        self.assertEqual(proposal["status"], "rejected")
        self.assertEqual(proposal["requires_human_approval"], 1)
        self.assertEqual(approval["decision"], "rejected")
        self.assertNotEqual(proposal["status"], "pending")
        self.assertNotEqual(approval["decision"], "approved")
'''

path.write_text(source.replace(anchor, test + anchor))
PY

echo
echo "===== TARGETED HISTORY POLICY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_analysis_history_policy -v

echo
echo "===== FULL TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest discover \
  -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== CHANGE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  tests/test_analysis_history_policy.py

echo
echo "===== DIFF ====="
git diff -- tests/test_analysis_history_policy.py || true

echo
echo "REJECTED ACTION METADATA TEST COMPLETE"
```

| 項目 | 保存された値 |
|---|---|
| `action_proposals.status` | `rejected` |
| `requires_human_approval` | `1` |
| `action_approvals.decision` | `rejected` |

全49件のテストが合格しました。IP アドレスや TTL が履歴に残ることと、操作が実行できることは区別されています。

> **注意：** 今の AI Defense Manager には、承認の API・承認した操作を取り出す処理・ファイアウォールへの遮断の指示・操作を実行する処理はありません。将来、実行の機能を作るときは、`status = 'pending'`・`decision = 'approved'`・人間の承認が済んでいることを必ず条件にします。

# 第2章　送信元の IP がどこで落ちるかを調べる

## 2.1　VM 230 の変換

> **実行先：VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

echo "===== 1. WAZUH RELAY CONVERSION IMPLEMENTATION ====="
grep -n -A130 -B15 -E \
  '^def _convert_alert|^def _severity|^async def fetch_wazuh_events' \
  app/services/wazuh_relay.py

echo
echo "===== 2. SECURITY EVENT SCHEMA ====="
sed -n '1,240p' app/schemas/security_event.py

echo
echo "===== 3. WAZUH RELAY TEST INVENTORY ====="
find tests -maxdepth 1 -type f \
  -iname '*wazuh*' -printf '%f\n' | sort

echo
echo "===== 4. WAZUH FIELD EXTRACTION REFERENCES ====="
grep -RInE \
  --include='*.py' \
  'source_ip|destination_ip|agent_name|srcip|dstip|agent.*name|data\.src|data\.dst|full_log' \
  app/services app/schemas tests

echo
echo "===== 5. RELAY CONFIGURATION REFERENCES (VALUES OMITTED) ====="
grep -RInE \
  --include='*.py' \
  'WAZUH|wazuh|INDEXER|indexer|_source|fields' \
  app/services/wazuh_relay.py app/core

echo
echo "===== READ-ONLY WAZUH MAPPING REVIEW COMPLETE ====="
```

VM 230 の `_convert_alert()` は、`agent.name`・送信元の IP・宛先の IP を取り出していませんでした。一方、`SecurityEvent` には `agent_name`・`source_ip`・`destination_ip` の項目がすでにあります。

## 2.2　Relay の許可する項目

> **実行先：VM 220**

```bash
set -euo pipefail

ROOT=/opt/ai-defense-relay
cd "$ROOT"

echo "===== 1. RELAY API ROUTE ====="
grep -n -A100 -B15 -E \
  'def do_GET|async def.*alerts|/v1/alerts|alerts' \
  relay.py

echo
echo "===== 2. ALERT NORMALIZATION REFERENCES ====="
grep -n -A100 -B15 -E \
  'rule\.level|rule\.groups|agent\.id|_source|srcip|dstip|agent.*name|timestamp' \
  relay.py

echo
echo "===== 3. RELAY PROJECT FILE INVENTORY ====="
find "$ROOT" -maxdepth 3 -type f \
  ! -path '*/__pycache__/*' \
  -printf '%p\n' | sort

echo
echo "===== 4. SERVICE STATE (READ ONLY) ====="
systemctl is-active ai-defense-relay.service

echo
echo "===== RELAY MAPPING REVIEW COMPLETE ====="
```

Relay の `ALLOWED_FIELDS` は、次の7項目に限られていました（第49部）。

```python
ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)
```

この一覧に無い項目は、Indexer を検索する時点で取得の対象から外れます。`sanitize_alert()` も許可した項目しか返しません。VM 230 だけを直しても IP アドレスは届かないので、VM 220 と VM 230 の両方を直します。

## 2.3　Indexer に項目があるか

Relay の認証情報は、Relay のサービスを動かすときにだけ渡される作りです（systemd の `LoadCredential`）。普通の root のシェルからは見えません。

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. RELAY SYSTEMD UNIT FILE ====="
systemctl cat ai-defense-relay.service

echo
echo "===== 2. CREDENTIAL DIRECTIVE METADATA ====="
systemctl show ai-defense-relay.service \
  -p LoadCredential -p LoadCredentialEncrypted \
  -p User -p Group -p EnvironmentFiles \
  --no-pager

echo
echo "===== 3. SYSTEMD VERSION ====="
systemd --version | head -n 1

echo
echo "===== 4. RELAY SOURCE FIELD ALLOWLIST ====="
sed -n '18,30p' /opt/ai-defense-relay/relay.py

echo
echo "===== READ-ONLY CREDENTIAL CONFIGURATION REVIEW COMPLETE ====="
```

同じ受け渡しの方式で、一時的な読み取り専用のプロセスから Indexer に問い合わせ、直近7日間のアラートに3つの項目があるかだけを数えます。イベントの本文・IP アドレス・認証情報は表示しません。

> **実行先：VM 220**

```bash
set -euo pipefail

UNIT="ai-defense-indexer-field-check-$(date +%s)"

systemd-run \
  --quiet \
  --wait \
  --pipe \
  --collect \
  --unit="$UNIT" \
  --uid=ai-defense-relay \
  --property="LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password" \
  --property="LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca" \
  /opt/ai-defense-relay/venv/bin/python -c '
import os
import json
import ssl
import base64
import urllib.request
from pathlib import Path

directory = Path(os.environ["CREDENTIALS_DIRECTORY"])
password = (directory / "indexer-password").read_bytes().strip().decode()
ca = directory / "indexer-ca"

auth = base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

context = ssl.create_default_context(cafile=str(ca))
endpoint = "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search"

fields = ("agent.name", "data.srcip", "data.dstip")

print("===== INDEXER FIELD EXISTENCE CHECK: LAST 7 DAYS =====")

for field in fields:
    body = {
        "size": 1,
        "track_total_hits": False,
        "_source": [field],
        "query": {
            "bool": {
                "filter": [
                    {"range": {"timestamp": {"gte": "now-7d"}}},
                    {"exists": {"field": field}}
                ]
            }
        }
    }

    request = urllib.request.Request(
        endpoint,
        data=json.dumps(body).encode(),
        headers={
            "Authorization": "Basic " + auth,
            "Content-Type": "application/json",
            "Accept": "application/json"
        },
        method="POST"
    )

    try:
        with urllib.request.urlopen(
            request, context=context, timeout=10
        ) as response:
            result = json.loads(response.read(1024 * 1024))

        hits = result.get("hits", {}).get("hits", [])
        status = "PRESENT" if hits else "NOT_FOUND_IN_7D"
        print(field + ": " + status)

    except Exception as exc:
        print(field + ": QUERY_FAILED (" + type(exc).__name__ + ")")
        raise SystemExit(1)

print("===== FIELD CHECK COMPLETE =====")
'
```

| 項目 | 直近7日間 | 扱い |
|---|---|---|
| `agent.name` | `PRESENT` | 取得の対象に足す |
| `data.srcip` | `PRESENT` | 取得の対象に足す |
| `data.dstip` | `NOT FOUND` | 任意の項目として足す（値が無いときは `None`） |

# 第3章　3つの項目を足す

変えるのは次の3つのファイルです。

| 場所 | ファイル | 内容 |
|---|---|---|
| VM 220 | `/opt/ai-defense-relay/relay.py` | 許可する項目に3つを足し、`agent.name` の長さと IP アドレスの形式を確かめる |
| VM 230 | `app/services/wazuh_relay.py` | 3つの項目を `SecurityEvent` に入れる。不正な IP は既存の Pydantic の検証で拒否 |
| VM 230 | `tests/test_wazuh_relay.py`（新規） | 正しい IP・エージェント名の変換、宛先の IP が無いとき、不正な値の拒否、既存の項目の互換性 |

## 3.1　Relay を直す

> **実行先：VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

python3 - <<'PY'
from pathlib import Path
import hashlib
import ipaddress

path = Path("/opt/ai-defense-relay/relay.py")
source = path.read_text(encoding="utf-8")

old_import = "import re\n"
new_import = "import ipaddress\nimport re\n"

old_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)'''

new_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
    "agent.name",
    "data.srcip",
    "data.dstip",
)'''

old_decoder = '''        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value
'''

new_decoder = '''        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value

        elif field == "agent.name":
            if not isinstance(value, str) or not value or len(value) > 128:
                return None
            result[field] = value

        elif field in ("data.srcip", "data.dstip"):
            if not isinstance(value, str):
                return None
            try:
                result[field] = str(ipaddress.ip_address(value))
            except ValueError:
                return None
'''

for label, old in (
    ("import", old_import),
    ("allowlist", old_fields),
    ("decoder branch", old_decoder),
):
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: expected one {label} match, found {count}")

updated = source.replace(old_import, new_import, 1)
updated = updated.replace(old_fields, new_fields, 1)
updated = updated.replace(old_decoder, new_decoder, 1)

compile(updated, str(path), "exec")
path.write_text(updated, encoding="utf-8")

print("RELAY_SOURCE_UPDATED=YES")
print("PYTHON_COMPILE=PASS")
print("NEW_FIELDS=agent.name,data.srcip,data.dstip")
print("FILE_SHA256=" + hashlib.sha256(path.read_bytes()).hexdigest())
PY

echo
echo "===== RELAY CHANGE VERIFICATION ====="
grep -n -A12 'ALLOWED_FIELDS = (' relay.py
grep -n -A24 'elif field == "decoder.name"' relay.py
echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-relay.service
```

許可する項目に `agent.name`・`data.srcip`・`data.dstip` が入り、IP アドレスの形式の検証も入りました。Relay のサービスは再起動していません。

## 3.2　VM 230 の変換とテスト

> **実行先：VM 230**

```bash
set -euo pipefail
ROOT=/opt/ai-defense-manager
cd "$ROOT"

"$ROOT/venv/bin/python" - <<'PY'
from pathlib import Path
import hashlib

path = Path("app/services/wazuh_relay.py")
source = path.read_text(encoding="utf-8")

old_extract = '''    agent_id = alert.get("agent.id")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
'''
new_extract = '''    agent_id = alert.get("agent.id")
    agent_name = alert.get("agent.name")
    source_ip = alert.get("data.srcip")
    destination_ip = alert.get("data.dstip")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
'''
old_agent_validation = '''    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if not isinstance(groups, list) or len(groups) > 32:
'''
new_agent_validation = '''    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if agent_name is not None:
        if (
            not isinstance(agent_name, str)
            or not agent_name
            or len(agent_name) > 128
        ):
            raise ValueError("Invalid agent name")

    if source_ip is not None and not isinstance(source_ip, str):
        raise ValueError("Invalid source IP")
    if destination_ip is not None and not isinstance(destination_ip, str):
        raise ValueError("Invalid destination IP")

    if not isinstance(groups, list) or len(groups) > 32:
'''
old_return = '''        agent_id=agent_id,
        event_category=category,
        event_summary=summary,
'''
new_return = '''        agent_id=agent_id,
        agent_name=agent_name,
        source_ip=source_ip,
        destination_ip=destination_ip,
        event_category=category,
        event_summary=summary,
'''

for label, old in (
    ("field extraction", old_extract),
    ("field validation", old_agent_validation),
    ("SecurityEvent mapping", old_return),
):
    if source.count(old) != 1:
        raise SystemExit(
            f"ABORT: expected one {label} anchor, found {source.count(old)}"
        )

updated = source.replace(old_extract, new_extract, 1)
updated = updated.replace(old_agent_validation, new_agent_validation, 1)
updated = updated.replace(old_return, new_return, 1)
compile(updated, str(path), "exec")
path.write_text(updated, encoding="utf-8")
print("WAZUH_RELAY_CONVERTER_UPDATED=YES")
print("CONVERTER_SHA256=" + hashlib.sha256(path.read_bytes()).hexdigest())

test_path = Path("tests/test_wazuh_relay.py")
if test_path.exists():
    raise SystemExit("ABORT: tests/test_wazuh_relay.py already exists")

test_source = '''import unittest
from datetime import datetime, timezone

from pydantic import ValidationError

from app.services.wazuh_relay import _convert_alert


def make_alert(**overrides):
    alert = {
        "timestamp": "2026-11-27T00:00:00+00:00",
        "rule.level": 8,
        "rule.id": "5710",
        "rule.description": "SSH authentication failure",
        "rule.groups": ["sshd"],
        "agent.id": "001",
    }
    alert.update(overrides)
    return alert


class TestWazuhRelayConversion(unittest.TestCase):
    def test_maps_agent_name_and_source_and_destination_ip(self):
        event = _convert_alert(make_alert(
            **{
                "agent.name": "worker-01",
                "data.srcip": "203.0.113.10",
                "data.dstip": "192.0.2.20",
            }
        ))
        self.assertEqual(event.agent_name, "worker-01")
        self.assertEqual(event.source_ip, "203.0.113.10")
        self.assertEqual(event.destination_ip, "192.0.2.20")
        self.assertEqual(event.agent_id, "001")
        self.assertEqual(event.source, "wazuh")

    def test_missing_optional_fields_remain_none(self):
        event = _convert_alert(make_alert())
        self.assertIsNone(event.agent_name)
        self.assertIsNone(event.source_ip)
        self.assertIsNone(event.destination_ip)

    def test_accepts_source_ip_without_destination_ip(self):
        event = _convert_alert(make_alert(**{"data.srcip": "198.51.100.7"}))
        self.assertEqual(event.source_ip, "198.51.100.7")
        self.assertIsNone(event.destination_ip)

    def test_rejects_invalid_source_ip(self):
        with self.assertRaises(ValidationError):
            _convert_alert(make_alert(**{"data.srcip": "not-an-ip"}))

    def test_rejects_invalid_destination_ip(self):
        with self.assertRaises(ValidationError):
            _convert_alert(make_alert(**{"data.dstip": "999.1.1.1"}))

    def test_rejects_non_string_ip(self):
        with self.assertRaises(ValueError):
            _convert_alert(make_alert(**{"data.srcip": 123}))

    def test_rejects_empty_agent_name(self):
        with self.assertRaises(ValueError):
            _convert_alert(make_alert(**{"agent.name": ""}))

    def test_rejects_overlong_agent_name(self):
        with self.assertRaises(ValueError):
            _convert_alert(make_alert(**{"agent.name": "a" * 129}))

    def test_preserves_existing_severity_mapping(self):
        event = _convert_alert(make_alert(**{"rule.level": 12}))
        self.assertEqual(event.severity, "high")
        self.assertEqual(
            event.observed_at,
            datetime(2026, 11, 27, tzinfo=timezone.utc),
        )


if __name__ == "__main__":
    unittest.main()
'''

compile(test_source, str(test_path), "exec")
test_path.write_text(test_source, encoding="utf-8")
print("NEW_TEST_FILE_CREATED=YES")
print("TEST_FILE_SHA256=" + hashlib.sha256(test_path.read_bytes()).hexdigest())
PY

echo
echo "===== 1. PYTHON SYNTAX CHECK ====="
"$ROOT/venv/bin/python" -m py_compile \
  app/services/wazuh_relay.py \
  tests/test_wazuh_relay.py

echo
echo "===== 2. TARGETED WAZUH RELAY TESTS ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  tests.test_wazuh_relay -v

echo
echo "===== 3. FULL UNIT TEST SUITE ====="
PYTHONPATH="$ROOT" "$ROOT/venv/bin/python" -m unittest \
  discover -s "$ROOT/tests" -p 'test_*.py' -v

echo
echo "===== 4. FILE METADATA ====="
stat -c '%n | %U:%G | %a | %s bytes' \
  app/services/wazuh_relay.py \
  tests/test_wazuh_relay.py

echo
echo "===== 5. SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service

echo
echo "===== VM230 WAZUH MAPPING CHANGE COMPLETE ====="
```

| 確認した項目 | 結果 |
|---|---|
| `agent_name`・`source_ip`・`destination_ip` への変換 | 完了 |
| 新しいテスト | 9件 合格 |
| 全テスト | 58件 合格 |
| Python の構文の確認 | 合格 |
| `ai-defense-manager.service` | `active`（再起動していない） |

# 第4章　Relay に反映して取得する

## 4.1　動いている Relay との違い

> **実行先：VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. RELAY PYTHON SYNTAX CHECK ====="
venv/bin/python -m py_compile relay.py
echo "PYTHON_COMPILE=PASS"

echo
echo "===== 2. RELAY SOURCE HASH ====="
sha256sum relay.py

echo
echo "===== 3. SYSTEMD UNIT AND PROCESS METADATA ====="
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p ExecMainStartTimestamp \
  -p NRestarts --no-pager

PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ "$PID" -gt 0 ] && [ -r "/proc/$PID/cmdline" ]; then
  echo "RUNNING_PROCESS_CMDLINE:"
  tr '\0' ' ' < "/proc/$PID/cmdline"
  echo
  echo "RUNNING_PROCESS_START:"
  ps -p "$PID" -o lstart=,etime=
else
  echo "RUNNING_PROCESS_NOT_AVAILABLE"
fi

echo
echo "===== 4. SERVICE JOURNAL: RECENT STATUS ONLY ====="
journalctl -u ai-defense-relay.service -n 12 --no-pager \
  -o short-iso | sed -E \
  's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g'

echo
echo "===== 5. SERVICE STATE ====="
systemctl is-active ai-defense-relay.service

echo
echo "===== READ-ONLY RELAY VALIDATION COMPLETE ====="
```

構文の確認は合格でした。動いている Relay のプロセスはソースを変える前に起動したものなので、新しい3つの項目は、まだ反映されていません。

## 4.2　Relay を再起動する

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. RESTART WAZUH RELAY ====="
systemctl restart ai-defense-relay.service

echo
echo "===== 2. SERVICE STATUS ====="
systemctl is-active ai-defense-relay.service
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID \
  -p NRestarts -p ExecMainStartTimestamp --no-pager

echo
echo "===== 3. LISTENING SOCKET ====="
ss -ltnp 'sport = :8765'

echo
echo "===== 4. STARTUP JOURNAL ====="
journalctl -u ai-defense-relay.service -n 8 --no-pager \
  -o short-iso

echo
echo "===== 5. RELAY SOURCE HASH ====="
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "===== RELAY RESTART VERIFICATION COMPLETE ====="
```

再起動は終わり、PID が `210402` に変わりました。すぐあとの `ss` では待ち受けが見えなかったので、確かめ直します。

> **実行先：VM 220**

```bash
set -u

echo "===== 1. PROCESS STATUS ====="
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
ps -p "$PID" -o pid=,stat=,etime=,comm=,args=

echo
echo "===== 2. LISTENING SOCKETS ====="
ss -ltnp | grep -E '(:8765[[:space:]]|State)' || true

echo
echo "===== 3. JOURNAL SINCE RESTART ====="
journalctl -u ai-defense-relay.service \
  --since "2026-11-26 23:53:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== 4. LOCAL HEALTH HTTP CHECK ====="
curl --silent --show-error --max-time 5 \
  --output /dev/null \
  --write-out 'HTTP_STATUS=%{http_code}\nCONNECT=%{time_connect}s\nTOTAL=%{time_total}s\n' \
  http://192.168.0.220:8765/health || true

echo
echo "===== 5. SERVICE STATE ====="
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== DIAGNOSTIC COMPLETE ====="
```

8765番ポートで待ち受けていることを確かめました。

> **注意：** VM 220 から Relay に直接 HTTPS でつなぐと `403` が返ります。Relay は、接続元の IP が `ALLOWED_CLIENT`（`192.168.0.221`＝VM 230）であることと、正しい Bearer トークンの両方を求めるからです（`/health` も同じ）。故障ではありません。確認は VM 230 から行います。

## 4.3　VM 230 から取得する

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. WAZUH RELAY CLIENT IMPLEMENTATION ====="
grep -nE '^(async def |def |class )|Authorization|Bearer|https?://|verify=|cert=|headers=|timeout=' \
  app/services/wazuh_relay.py \
  | sed -E 's/(Bearer[[:space:]]+)[^"'\'' ]+/\1[REDACTED]/g'

echo
echo "===== 2. RELAY SETTINGS REFERENCES ====="
grep -RInE 'WAZUH_RELAY|RELAY_URL|RELAY_TOKEN|relay.*token|relay.*url|wazuh.*relay' \
  app config \
  --include='*.py' --include='*.toml' --include='*.yaml' --include='*.yml' \
  | sed -E 's/(token|password|secret)([[:space:]]*=[[:space:]]*)[^, )]+/\1\2[REDACTED]/Ig' \
  | head -80

echo
echo "===== 3. SERVICE CREDENTIAL REFERENCES ====="
systemctl show ai-defense-manager.service \
  -p LoadCredential -p LoadCredentialEncrypted --no-pager

echo
echo "===== RELAY CLIENT DISCOVERY COMPLETE ====="
```

接続先は `https://192.168.0.220:8765/` で、CA 証明書と Bearer トークンは専用のファイルから読みます。独自に認証の処理を組まず、既存の `fetch_wazuh_events()` を使います。

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. FETCH FUNCTION SIGNATURE ====="
sed -n '128,180p' app/services/wazuh_relay.py

echo
echo "===== 2. CREDENTIAL FILE METADATA ====="
for f in \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -e "$f" ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s TYPE=%F' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "===== 3. SERVICE ACCOUNT ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ActiveState -p MainPID --no-pager

echo
echo "===== CREDENTIAL METADATA CHECK COMPLETE ====="
```

直近60分・最大100件を取得します。通信は Relay への HTTPS の GET だけで、DB へのアクセスやサービスの再起動はありません。

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== VM230: READ-ONLY RELAY FIELD-FLOW TEST ====="

PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=60)

        print("RELAY_GET=SUCCESS")
        print(f"EVENT_COUNT={len(events)}")
        print(f"AGENT_NAME_PRESENT={sum(bool(e.agent_name) for e in events)}")
        print(f"SOURCE_IP_PRESENT={sum(bool(e.source_ip) for e in events)}")
        print(f"DESTINATION_IP_PRESENT={sum(bool(e.destination_ip) for e in events)}")
        print(f"EVENTS_WITH_ANY_NEW_FIELD={sum(bool(e.agent_name or e.source_ip or e.destination_ip) for e in events)}")

    except Exception as exc:
        print("RELAY_GET=FAILED")
        print(f"ERROR_TYPE={type(exc).__name__}")
        print(f"ERROR_MESSAGE={str(exc)[:300]}")

asyncio.run(main())
PY

echo
echo "===== SERVICE STATE (NO RESTART) ====="
systemctl is-active ai-defense-manager.service

echo
echo "===== RELAY FIELD-FLOW TEST COMPLETE ====="
```

TLS と認証の付いた GET は成功しましたが、取得したイベントは0件でした。期間を24時間に広げます。

> **実行先：VM 230**

```bash
set -euo pipefail
cd /opt/ai-defense-manager

echo "===== VM230: READ-ONLY RELAY FIELD-FLOW TEST (24H) ====="

PYTHONPATH=/opt/ai-defense-manager \
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=1440)

        print("RELAY_GET=SUCCESS")
        print("LOOKBACK_MINUTES=1440")
        print(f"EVENT_COUNT={len(events)}")
        print(f"AGENT_NAME_PRESENT={sum(bool(e.agent_name) for e in events)}")
        print(f"SOURCE_IP_PRESENT={sum(bool(e.source_ip) for e in events)}")
        print(f"DESTINATION_IP_PRESENT={sum(bool(e.destination_ip) for e in events)}")
        print(f"EVENTS_WITH_ANY_NEW_FIELD={sum(bool(e.agent_name or e.source_ip or e.destination_ip) for e in events)}")

    except Exception as exc:
        print("RELAY_GET=FAILED")
        print(f"ERROR_TYPE={type(exc).__name__}")
        print(f"ERROR_MESSAGE={str(exc)[:300]}")

asyncio.run(main())
PY

echo
echo "===== SERVICE STATE ====="
systemctl is-active ai-defense-manager.service
echo "===== TEST COMPLETE ====="
```

24時間でも0件でした。3つの項目が実際のイベントで届くかは、まだ確かめられていません。原因は第74部で調べます。

# おわりに

第73部で、拒否した操作のテストを足し、送信元の IP などを Relay から VM 230 まで渡せるようにしました。

| 項目 | 結果 |
|---|---|
| 拒否した操作 | IP・TTL が入っていても `rejected` のまま（全49件 合格） |
| Relay | `agent.name`・`data.srcip`・`data.dstip` を許可し、形式を確かめる。再起動して反映 |
| VM 230 | 3つの項目を `SecurityEvent` に変換（全58件 合格） |
| VM 230 から Relay | TLS・Bearer の認証付きの取得に成功。ただし直近24時間のイベントは0件 |

次の第74部では、イベントが0件だった原因を調べます。
