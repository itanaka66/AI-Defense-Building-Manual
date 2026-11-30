---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第49部　Relayが返す項目を7つに絞る"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第49部です。第48部で、VM 230 の AI Defense Manager が Wazuh のイベントを7項目に絞って受け取り、`rule.groups` で分類するように変えました。ここでは、VM 220 の中継 API（Relay）が返すデータを、それに合わせます。

1. ポート 8765 で待ち受けている Relay と、その実装のファイルを特定する
2. Relay の返すデータと、VM 230 が期待する形を比べる
3. `relay.py` を控えてから、返す項目を7つに限り、`rule.groups` を確かめる処理を足す
4. 差分を確かめ、Relay のサービスだけを再起動する

Relay の再起動のほかは、Indexer への通信や VM 230 からの実際の通信はしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

# 第1章　Relay を調べる

## 1.1　ポート 8765 のサービス

認証の情報やプロセスの引数は表示しません。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY ENDPOINT SERVICE AUDIT ====="

echo
echo "--- TCP listener on port 8765 ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Candidate service units ---"
systemctl list-units --type=service --all --no-legend |
  grep -Ei 'relay|wazuh|filter' |
  sed -E 's/[[:space:]]+/ /g'

echo
echo "--- Candidate installed unit files ---"
systemctl list-unit-files --type=service --no-legend |
  grep -Ei 'relay|wazuh|filter'

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
```

`192.168.0.220:8765` で待ち受けているのは、動いている `ai-defense-relay.service` でした。

## 1.2　実装のファイル

> **実行先：VM 220**

```bash
echo "===== VM220: AI DEFENSE RELAY IMPLEMENTATION LOCATION ====="

echo
echo "--- Service metadata (no command arguments or environment) ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p User \
  -p Group \
  -p WorkingDirectory \
  -p FragmentPath

echo
echo "--- Running process executable and working directory ---"
RELAY_PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ -n "$RELAY_PID" ] && [ "$RELAY_PID" != "0" ]; then
  readlink -f "/proc/$RELAY_PID/exe"
  readlink -f "/proc/$RELAY_PID/cwd"
  echo
  echo "--- Python source files under service working directory ---"
  RELAY_CWD="$(readlink -f "/proc/$RELAY_PID/cwd")"
  find "$RELAY_CWD" -maxdepth 3 -type f -name '*.py' -printf '%p\n' 2>/dev/null | sort
else
  echo "RELAY_MAINPID_UNAVAILABLE"
fi

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
```

実装は `/opt/ai-defense-relay/relay.py` でした。

## 1.3　返すデータの作り方

ファイル全体ではなく、ルートの定義・JSON の生成・イベントの正規化に関係するところだけを取り出します。トークンや秘密の鍵は表示しません。

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY RESPONSE CONTRACT REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Endpoint and response construction locations ---"
grep -n -E \
  '(/v1/alerts|alerts|JSONResponse|jsonify|return |rule\.groups|rule\.level|rule\.id|decoder\.name|agent\.id)' \
  relay.py

echo
echo "--- Source with line numbers ---"
nl -ba relay.py | sed -n '1,280p'

echo
echo "NO_SERVICE_RESTART=YES"
echo "NO_NETWORK_REQUESTS=YES"
echo "NO_CONFIGURATION_CHANGES=YES"
```

VM 230 の新しい `_convert_alert()` は `rule.groups` を必須にしていますが、Relay は次の状態でした。

| 項目 | いま | 必要な状態 |
|---|---|---|
| `timestamp`・`agent.id`・`rule.level`・`rule.description`・`rule.id`・`decoder.name` | 取って返す | そのまま |
| `rule.groups` | **取っていない** | 足す |
| `agent.ip`・`agent.name`・`manager.name`・`location` | 取って返す | **除く** |

# 第2章　Relay を直す

## 2.1　控える

サービスは止めず、通信もしません。

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY PRE-CHANGE BACKUP ====="

SOURCE="/opt/ai-defense-relay/relay.py"
BACKUP_DIR="/var/backups/ai-defense-relay"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$BACKUP_DIR/$STAMP"

echo
echo "--- Source metadata ---"
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$SOURCE"

echo
echo "--- Create backup ---"
mkdir -p "$BACKUP"
cp -a "$SOURCE" "$BACKUP/relay.py"

echo
echo "--- SHA256 verification ---"
SOURCE_HASH="$(sha256sum "$SOURCE" | awk '{print $1}')"
BACKUP_HASH="$(sha256sum "$BACKUP/relay.py" | awk '{print $1}')"

echo "SOURCE_SHA256=$SOURCE_HASH"
echo "BACKUP_SHA256=$BACKUP_HASH"

if [ "$SOURCE_HASH" = "$BACKUP_HASH" ]; then
  echo "BACKUP_INTEGRITY=PASS"
else
  echo "BACKUP_INTEGRITY=FAIL"
fi

echo
echo "--- Backup metadata ---"
stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$BACKUP/relay.py"

echo
echo "BACKUP_PATH=$BACKUP"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "SOURCE_MODIFIED=NO"
```

控えは `/var/backups/ai-defense-relay/20261123-044701/relay.py` で、SHA256 は元と一致し、所有者・権限は `root:ai-defense-relay`・`640` です。

## 2.2　直す場所を読む

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: PRE-EDIT SOURCE REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Field allowlist and sanitizer definitions ---"
grep -n -E 'ALLOWED_FIELDS|def sanitize_alert|def .*alert|def .*event' relay.py

echo
echo "--- Relevant source sections ---"
nl -ba relay.py | sed -n '1,250p'

echo
echo "--- Backup integrity recheck ---"
sha256sum relay.py \
  /var/backups/ai-defense-relay/20261123-044701/relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
```

## 2.3　直す

直すのは次の3つです。

1. `ALLOWED_FIELDS` を7項目に限り、`agent.ip`・`agent.name`・`manager.name`・`location` を取らない
2. `sanitize_alert()` に、`rule.groups` がリストであることなどを確かめる処理を足す。正しくないイベントは除き、ほかの正しいイベントの処理は続ける
3. 確かめて除いたイベントを、返す `alerts` に入れない

`decoder.name` は Relay では確かめて通しますが、VM 230 から AI には送りません。控えを確かめてから直し、書き込む前に構文の検査と合成したデータの試験を行います。

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: SAFE NORMALIZATION PATCH ====="

cd /opt/ai-defense-relay

python3 - <<'PY'
import ast
import hashlib
import os
import re
import stat
import tempfile
from pathlib import Path

source_path = Path("/opt/ai-defense-relay/relay.py")
backup_path = Path(
    "/var/backups/ai-defense-relay/20261123-044701/relay.py"
)

original = source_path.read_text(encoding="utf-8")
backup = backup_path.read_bytes()

def sha256(data):
    return hashlib.sha256(data).hexdigest()

if sha256(original.encode("utf-8")) != sha256(backup):
    raise RuntimeError("Backup/source mismatch; refusing modification")

old_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "agent.id",
    "agent.ip",
    "agent.name",
    "manager.name",
    "rule.level",
    "rule.description",
    "rule.id",
    "location",
    "decoder.name",
)'''

new_fields = '''ALLOWED_FIELDS = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)'''

old_function = '''def sanitize_alert(source):
    result = {}
    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "rule.level":
            if isinstance(value, int) and not isinstance(value, bool):
                result[field] = value
        elif isinstance(value, str):
            result[field] = value[:512]

    return result'''

new_function = '''def sanitize_alert(source):
    if not isinstance(source, dict):
        return None

    result = {}

    for field in ALLOWED_FIELDS:
        value = source
        for part in field.split("."):
            if not isinstance(value, dict):
                value = None
                break
            value = value.get(part)

        if value is None:
            continue

        if field == "timestamp":
            if not isinstance(value, str) or not value or len(value) > 64:
                return None
            result[field] = value

        elif field == "rule.level":
            if (
                isinstance(value, bool)
                or not isinstance(value, int)
                or not 0 <= value <= 16
            ):
                return None
            result[field] = value

        elif field == "rule.groups":
            if not isinstance(value, list) or len(value) > 32:
                return None

            normalized_groups = []
            for group in value:
                if not isinstance(group, str):
                    return None
                group = group.strip().lower()
                if (
                    not group
                    or len(group) > 64
                    or not re.fullmatch(r"[a-z0-9_-]+", group)
                ):
                    return None
                normalized_groups.append(group)

            result[field] = normalized_groups

        elif field in ("rule.id", "agent.id"):
            if not isinstance(value, str):
                return None
            if not re.fullmatch(r"[0-9]{1,16}", value):
                return None
            result[field] = value

        elif field == "rule.description":
            if not isinstance(value, str):
                return None
            result[field] = value[:512]

        elif field == "decoder.name":
            if not isinstance(value, str) or len(value) > 64:
                return None
            result[field] = value

    # VM230 requires timestamp, rule.level, and rule.groups.
    if not all(
        field in result
        for field in ("timestamp", "rule.level", "rule.groups")
    ):
        return None

    return result'''

old_alerts = '''            alerts = [
                sanitize_alert(hit.get("_source", {}))
                for hit in hits
                if isinstance(hit.get("_source"), dict)
            ]'''

new_alerts = '''            alerts = [
                sanitized
                for hit in hits
                if isinstance(hit.get("_source"), dict)
                for sanitized in [sanitize_alert(hit["_source"])]
                if sanitized is not None
            ]'''

for label, old, new in (
    ("allowlist", old_fields, new_fields),
    ("sanitizer", old_function, new_function),
    ("alerts filter", old_alerts, new_alerts),
):
    count = original.count(old)
    if count != 1:
        raise RuntimeError(
            f"Expected exactly one {label} target; found {count}"
        )

proposed = original.replace(old_fields, new_fields)
proposed = proposed.replace(old_function, new_function)
proposed = proposed.replace(old_alerts, new_alerts)

# Syntax validation before writing.
compile(proposed, str(source_path), "exec")
tree = ast.parse(proposed)

# Isolated synthetic tests of the actual proposed sanitizer.
selected = []
for node in tree.body:
    if isinstance(node, (ast.Assign, ast.FunctionDef)):
        if isinstance(node, ast.Assign):
            if any(
                isinstance(target, ast.Name)
                and target.id == "ALLOWED_FIELDS"
                for target in node.targets
            ):
                selected.append(node)
        elif node.name == "sanitize_alert":
            selected.append(node)

namespace = {"re": re}
exec(
    compile(
        ast.Module(body=selected, type_ignores=[]),
        "<isolated-sanitizer-test>",
        "exec",
    ),
    namespace,
)

allowed = namespace["ALLOWED_FIELDS"]
sanitize = namespace["sanitize_alert"]

expected = (
    "timestamp",
    "rule.id",
    "rule.level",
    "rule.groups",
    "rule.description",
    "decoder.name",
    "agent.id",
)
assert allowed == expected, allowed

sample = {
    "timestamp": "2026-11-23T04:00:00+09:00",
    "agent": {
        "id": "001",
        "ip": "203.0.113.10",
        "name": "must-not-leak",
    },
    "manager": {"name": "must-not-leak"},
    "location": "must-not-leak",
    "rule": {
        "id": "100103",
        "level": 7,
        "groups": [" PostgreSQL ", "ERROR"],
        "description": "PostgreSQL ERROR event detected",
    },
    "decoder": {"name": "json"},
    "full_log": "must-not-leak",
    "data": {"command": "must-not-leak"},
}

result = sanitize(sample)
assert result is not None
assert set(result) == set(expected), set(result)
assert result["rule.groups"] == ["postgresql", "error"]
assert result["agent.id"] == "001"
assert result["decoder.name"] == "json"

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["valid", "bad group"]
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["x" * 65]
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": ["valid"] * 33
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "level": True
}}) is None

assert sanitize({**sample, "rule": {
    **sample["rule"], "groups": "postgresql"
}}) is None

assert sanitize({"rule": sample["rule"]}) is None

print("PREWRITE_SYNTAX=PASS")
print("PREWRITE_ALLOWLIST=PASS")
print("SYNTHETIC_VALID_EVENT=PASS")
print("SYNTHETIC_FORBIDDEN_FIELDS=PASS")
print("SYNTHETIC_INVALID_GROUPS_REJECTED=PASS")
print("SYNTHETIC_INVALID_LEVEL_REJECTED=PASS")
print("SYNTHETIC_REQUIRED_FIELDS=PASS")

# Preserve existing owner and mode; replace atomically.
metadata = source_path.stat()
fd, temporary_name = tempfile.mkstemp(
    prefix=".relay.py.",
    suffix=".tmp",
    dir=str(source_path.parent),
)

try:
    with os.fdopen(fd, "w", encoding="utf-8") as handle:
        handle.write(proposed)
        handle.flush()
        os.fsync(handle.fileno())

    os.chown(temporary_name, metadata.st_uid, metadata.st_gid)
    os.chmod(temporary_name, stat.S_IMODE(metadata.st_mode))
    os.replace(temporary_name, source_path)

    directory_fd = os.open(source_path.parent, os.O_DIRECTORY)
    try:
        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)

except Exception:
    try:
        os.unlink(temporary_name)
    except FileNotFoundError:
        pass
    raise

final = source_path.read_bytes()
compile(final, str(source_path), "exec")

if final != proposed.encode("utf-8"):
    raise RuntimeError("Post-write content mismatch")

if sha256(backup) != sha256(backup_path.read_bytes()):
    raise RuntimeError("Backup integrity changed")

print("SOURCE_WRITE=PASS")
print("POSTWRITE_SYNTAX=PASS")
print("BACKUP_INTEGRITY=PASS")
print("SOURCE_SHA256=" + sha256(final))
print("BACKUP_SHA256=" + sha256(backup))
print("SOURCE_OWNER_MODE=" + oct(stat.S_IMODE(source_path.stat().st_mode)))
print("PATCH_RESULT=SUCCESS")
PY

echo
echo "===== SERVICE AND NETWORK SAFETY ====="
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 書き込む前の構文・許可リスト | 合格 |
| 合成したデータ（正しいイベント・正しくないイベント） | 合格 |
| `ALLOWED_FIELDS` | 7項目 |
| `rule.groups` | リストの型・要素の数・文字の数・文字の種類を確かめる |
| 返さない項目 | `agent.ip`・`agent.name`・`manager.name`・`location`・`full_log`・`data` |
| 所有者・権限 | `root:ai-defense-relay`・`640` のまま |

## 2.4　差分を確かめる

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: POST-PATCH REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Source diff ---"
diff -u \
  /var/backups/ai-defense-relay/20261123-044701/relay.py \
  relay.py
DIFF_STATUS=$?
echo "DIFF_EXIT=$DIFF_STATUS"

echo
echo "--- Allowlist ---"
sed -n '19,115p' relay.py

echo
echo "--- Response filtering ---"
sed -n '205,240p' relay.py

echo
echo "--- Syntax check ---"
python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-relay/relay.py")
source = path.read_text(encoding="utf-8")
ast.parse(source, filename=str(path))
compile(source, str(path), "exec")
print("SYNTAX=PASS")
PY

echo
echo "--- File metadata and hashes ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' relay.py
sha256sum relay.py \
  /var/backups/ai-defense-relay/20261123-044701/relay.py

echo
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 許可した7項目 | 合格 |
| 禁止した項目を取らない | 合格 |
| `rule.groups` の確認と正規化 | 合格 |
| 正しくないイベントを除く・返さない | 合格 |
| Python の構文の検査 | 合格 |
| 所有者・権限・控え | 合格 |

`DIFF_EXIT=1` は、控えと意図した差分があることを表します。

# 第3章　Relay を再起動する

## 3.1　再起動

VM 220 の Relay のサービスだけを再起動します。

> **実行先：VM 220**

```bash
echo "===== AI DEFENSE RELAY: APPROVED SERVICE RESTART ====="

echo
echo "--- Restart service ---"
systemctl restart ai-defense-relay.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_EXIT=$RESTART_STATUS"

echo
echo "--- Active state ---"
systemctl is-active ai-defense-relay.service
ACTIVE_STATUS=$?
echo "ACTIVE_CHECK_EXIT=$ACTIVE_STATUS"

echo
echo "--- Service status ---"
systemctl status ai-defense-relay.service --no-pager -l

echo
echo "--- Main process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState \
  -p User \
  -p WorkingDirectory

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_RELAY_REQUEST=NOT_PERFORMED"
echo "DATABASE_ACCESSED=NO"
```

| 項目 | 結果 |
|---|---|
| 再起動 | 成功（終了コード `0`） |
| 状態 | `active`・`running` |
| 新しい MainPID | `17052` |
| 実行のユーザー | `ai-defense-relay` |
| 作業のディレクトリ | `/opt/ai-defense-relay` |

## 3.2　待ち受けを確かめる

> **実行先：VM 220**

```bash
echo "===== VM220: RELAY POST-RESTART LISTENER CHECK ====="

echo
echo "--- TCP listener ---"
ss -ltnp '( sport = :8765 )'

echo
echo "--- Process metadata ---"
systemctl show ai-defense-relay.service \
  -p MainPID \
  -p ActiveState \
  -p SubState

echo
echo "--- Source hash ---"
sha256sum /opt/ai-defense-relay/relay.py

echo
echo "INDEXER_TEST=NOT_PERFORMED"
echo "VM230_REQUEST=NOT_PERFORMED"
```

`192.168.0.220:8765` で待ち受け、systemd は `active (running)`、動いているプロセスとサービスの PID は同じでした。VM 220 の Relay は、新しい7項目の処理で動いています。

# おわりに

第49部で、Relay が返すデータを VM 230 の受け取る形に合わせました。

| 項目 | 結果 |
|---|---|
| 実装 | `/opt/ai-defense-relay/relay.py` |
| 控え | `/var/backups/ai-defense-relay/20261123-044701/relay.py` |
| 返す項目 | 7項目（`timestamp`・`rule.id`・`rule.level`・`rule.groups`・`rule.description`・`decoder.name`・`agent.id`） |
| 正しくないイベント | 除いて返さない |
| Relay | 再起動して新しいコードで動いている |
| VM 230 | コードは直したが、サービスはまだ再起動していない |

VM 230 のサービスを再起動する前に、VM 230 のアドレスを DHCP から固定のアドレスに変えます。次の第50部で行います。
