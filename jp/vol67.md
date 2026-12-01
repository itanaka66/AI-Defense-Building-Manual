---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第67部　Wazuhのローカルのルールの壊れを見つける"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第67部です。第66部で、VM 230 の FSS の検証を自動にしましたが、その結果を Wazuh に知らせる経路はありませんでした。ここでは、連携の前に VM 220 の Wazuh Manager の側を読み取りだけで調べます。

1. Wazuh Manager がエージェントを受け入れる構成かを確かめる
2. Relay（8765）の役割を調べる（読むだけの API で、イベントを入れる口ではない）
3. ローカルのルール `local_rules.xml` が XML として壊れていることを見つけ、作りを調べる
4. 本番のファイルには触れずに、直した候補のファイルを作る

設定の変更・エージェントの登録・通信の試験・サービスの再起動はしません。認証の情報や秘密の鍵も表示しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

# 第1章　Wazuh Manager と Relay

## 1.1　エージェントを受け入れる構成

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH MANAGER RECEIVER PREFLIGHT ====="

echo
echo "--- 1. Host identity and OS ---"
hostname
id
. /etc/os-release
echo "$PRETTY_NAME"

echo
echo "--- 2. Wazuh manager package ---"
dpkg-query -W -f='${Status} ${Version}\n' wazuh-manager 2>&1 || true

echo
echo "--- 3. Wazuh manager service state ---"
systemctl show wazuh-manager.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath 2>&1

echo
echo "--- 4. Wazuh manager process summary ---"
pgrep -a -f 'wazuh-manager|wazuh-analysisd|wazuh-remoted|wazuh-db|wazuh-logcollector' \
  || echo "NO_WAZUH_MANAGER_PROCESS_FOUND"

echo
echo "--- 5. Manager configuration metadata ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    stat -c '%A %a %U:%G %s %n' /var/ossec/etc/ossec.conf
    echo "MANAGER_CONFIG_EXISTS=YES"
else
    echo "MANAGER_CONFIG_EXISTS=NO"
fi

echo
echo "--- 6. Agent connection configuration (selected non-secret fields) ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    grep -nE '<remote>|</remote>|<connection>|</connection>|<port>|</port>|<protocol>|</protocol>|<secure>|</secure>|<queue_size>|</queue_size>|<agents_disconnection_time>|</agents_disconnection_time>' \
      /var/ossec/etc/ossec.conf 2>/dev/null || true
fi

echo
echo "--- 7. Wazuh enrollment service configuration (non-secret fields only) ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    awk '
      /<auth>/ { inside=1; print; next }
      inside {
        if ($0 ~ /<disabled>|<\/disabled>|<use_source_ip>|<\/use_source_ip>|<force>|<\/force>|<purge>|<\/purge>|<use_password>|<\/use_password>|<port>|<\/port>/)
          print
        if (/<\/auth>/) { print; inside=0 }
      }
    ' /var/ossec/etc/ossec.conf
fi

echo
echo "--- 8. TLS Relay service state ---"
systemctl list-units --type=service --all --no-legend \
  | grep -iE 'relay|tls' || true

echo
echo "--- 9. TCP listener summary for relevant ports ---"
ss -lntp 2>/dev/null \
  | awk 'NR==1 || /:8765[[:space:]]|:1514[[:space:]]|:1515[[:space:]]/'

echo
echo "--- 10. Wazuh manager agent inventory (counts only) ---"
if [ -x /var/ossec/bin/agent_control ]; then
    /var/ossec/bin/agent_control -l 2>&1 \
      | awk '
          /ID:/ { total++ }
          /Active/ { active++ }
          /Disconnected/ { disconnected++ }
          END {
            printf "AGENT_LIST_ENTRIES=%d\n", total
            printf "ACTIVE_LINES=%d\n", active
            printf "DISCONNECTED_LINES=%d\n", disconnected
          }'
else
    echo "AGENT_CONTROL_NOT_FOUND"
fi

echo
echo "--- 11. Wazuh manager recent service status ---"
systemctl show wazuh-manager.service \
  -p Result -p ExecMainStatus -p ActiveEnterTimestamp \
  -p ActiveState -p SubState

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
```

| 項目 | 結果 |
|---|---|
| Wazuh Manager 4.14.10 | `active (running)` |
| エージェントの通信 | TCP 1514（`secure`）で待ち受け |
| エージェントの登録 | TCP 1515 で待ち受け |
| 登録済みのエージェント | 5件 |
| Relay | `ai-defense-relay.service`、`192.168.0.220:8765` |

## 1.2　Relay の作り

> **実行先：VM 220**

```bash
echo "===== VM220: TLS RELAY IMPLEMENTATION DISCOVERY ====="

echo
echo "--- 1. Relay service systemd metadata ---"
systemctl show ai-defense-relay.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath \
  -p User -p Group -p WorkingDirectory \
  -p EnvironmentFiles

echo
echo "--- 2. Relay process executable and working directory ---"
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -d "/proc/$PID" ]; then
    printf 'PID=%s\n' "$PID"
    printf 'EXE='
    readlink "/proc/$PID/exe" || true
    printf 'CWD='
    readlink "/proc/$PID/cwd" || true
else
    echo "RELAY_PROCESS_NOT_FOUND"
fi

echo
echo "--- 3. Relay service unit file metadata ---"
UNIT="$(systemctl show ai-defense-relay.service -p FragmentPath --value)"
if [ -n "$UNIT" ] && [ -f "$UNIT" ]; then
    stat -c '%A %a %U:%G %s %n' "$UNIT"
else
    echo "UNIT_FILE_NOT_FOUND"
fi

echo
echo "--- 4. Relay working-directory file inventory ---"
if [ -n "$PID" ] && [ "$PID" != "0" ] && [ -d "/proc/$PID" ]; then
    RELAY_CWD="$(readlink -f "/proc/$PID/cwd")"
    if [ -d "$RELAY_CWD" ]; then
        find "$RELAY_CWD" -maxdepth 2 -type f \
          -printf '%M %u:%g %s %p\n' 2>/dev/null \
          | head -60
    fi
fi

echo
echo "--- 5. Relay-related systemd drop-in metadata ---"
systemctl show ai-defense-relay.service -p DropInPaths
systemctl show ai-defense-relay.service -p FragmentPath --value \
  | while IFS= read -r f; do
      [ -n "$f" ] && [ -d "${f}.d" ] && \
        find "${f}.d" -maxdepth 1 -type f \
          -printf '%M %u:%g %s %p\n'
    done

echo
echo "--- 6. Relay listener confirmation ---"
ss -lntp 2>/dev/null | awk 'NR==1 || /:8765[[:space:]]/'

echo
echo "--- 7. Wazuh custom integration and rules directory metadata ---"
for d in /var/ossec/integrations /var/ossec/etc/rules /var/ossec/etc/decoders; do
    if [ -d "$d" ]; then
        printf '\nDIRECTORY=%s\n' "$d"
        find "$d" -maxdepth 1 -type f \
          -printf '%M %u:%g %s %f\n' 2>/dev/null \
          | head -40
    else
        echo "NOT_FOUND=$d"
    fi
done

echo
echo "READ_ONLY_RELAY_DISCOVERY=YES"
echo "RELAY_CONFIG_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
```

Relay は `/opt/ai-defense-relay/relay.py` を Python 3.12 で動かし、専用のユーザー `ai-defense-relay` で動いています。Wazuh には `local_rules.xml` と `local_decoder.xml` がありました。

## 1.3　Relay の GET と POST

> **実行先：VM 220**

```bash
echo "===== VM220: TLS RELAY GET POST BEHAVIOR AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/opt/ai-defense-relay/relay.py")
tree = ast.parse(p.read_text(encoding="utf-8"))

cls = next(n for n in tree.body
           if isinstance(n, ast.ClassDef) and n.name == "RelayHandler")

for method_name in ("do_GET", "do_POST", "do_PUT", "do_DELETE"):
    method = next((n for n in cls.body
                   if isinstance(n, ast.FunctionDef) and n.name == method_name), None)
    print(f"\n--- {method_name} ---")
    if method is None:
        print("NOT_DEFINED")
        continue

    for node in ast.walk(method):
        if isinstance(node, ast.If):
            print(f"IF_CONDITION={ast.unparse(node.test)[:240]}")
        elif isinstance(node, ast.Call):
            func = ast.unparse(node.func)
            if any(x in func.lower() for x in (
                "send_json", "urlopen", "request", "json.loads",
                "json.dumps", "credential", "sanitize_alert"
            )):
                print(f"CALL={func}")
        elif isinstance(node, ast.Constant):
            if isinstance(node.value, (str, int)):
                v = node.value
                if isinstance(v, str) and (
                    v.startswith("/") or v in ("GET", "POST", "Unauthorized",
                                               "Not Found", "Method Not Allowed")
                ):
                    print(f"CONSTANT={v!r}")
                elif isinstance(v, int) and 100 <= v <= 599:
                    print(f"HTTP_STATUS={v}")

print("\n--- Helper function names and call relationships ---")
for node in tree.body:
    if isinstance(node, ast.FunctionDef):
        calls = sorted({
            ast.unparse(x.func)
            for x in ast.walk(node)
            if isinstance(x, ast.Call)
        })
        print(f"FUNCTION={node.name} CALLS={','.join(calls[:20])}")

print("\nSTATIC_ANALYSIS_ONLY=YES")
print("SOURCE_CONTENT_DISPLAYED=NO")
print("SECRET_VALUES_DISPLAYED=NO")
PY

echo
echo "--- Relay process health ---"
systemctl show ai-defense-relay.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts
```

| 項目 | 結果 |
|---|---|
| `GET /health` | 状態の確認 |
| `GET /v1/alerts` | Wazuh のアラートの検索（Indexer `127.0.0.1:9200`、`wazuh-alerts-4.x-*`） |
| 認証 | クライアントの IP の制限とトークン |
| `POST`・`PUT`・`DELETE` | `HTTP 405` |

Relay は Wazuh のアラートを**読む側**で、FSS の検証の結果を POST して Wazuh に入れる方式には使えません。

# 第2章　`local_rules.xml` の壊れ

## 2.1　ローカルのルールとデコーダー

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH CUSTOM RULE AND DECODER INVENTORY ====="

echo
echo "--- 1. Existing custom rule IDs and groups ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path

p = Path("/var/ossec/etc/rules/local_rules.xml")
if not p.is_file():
    print("LOCAL_RULES_NOT_FOUND")
else:
    try:
        root = ET.parse(p).getroot()
        for rule in root.iter("rule"):
            rid = rule.get("id", "")
            level = rule.get("level", "")
            description = rule.findtext("description", default="")
            groups = [
                (g.text or "").strip()
                for g in rule.findall("group")
            ]
            print(
                f"RULE_ID={rid} LEVEL={level} "
                f"GROUPS={','.join(groups)} "
                f"DESCRIPTION={description[:120]}"
            )
    except Exception as e:
        print(f"RULE_XML_PARSE_ERROR={type(e).__name__}")

print("\n--- 2. Existing decoder names ---")
p = Path("/var/ossec/etc/decoders/")

for f in sorted(p.glob("*.xml")):
    try:
        root = ET.parse(f).getroot()
        for decoder in root.iter("decoder"):
            name = decoder.get("name", "")
            if name:
                print(f"DECODER={name} FILE={f.name}")
    except Exception as e:
        print(f"DECODER_PARSE_ERROR FILE={f.name} TYPE={type(e).__name__}")

print("\n--- 3. Custom integration executable names ---")
p = Path("/var/ossec/integrations")
if p.is_dir():
    for f in sorted(p.iterdir()):
        if f.is_file():
            print(f"INTEGRATION_FILE={f.name}")
PY

echo
echo "--- 4. Wazuh manager service health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "READ_ONLY_INVENTORY=YES"
echo "WAZUH_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

`local_rules.xml` は Python の XML のパーサーで読めませんでした。`local_decoder.xml` は正常で、デコーダーは `local_decoder_example` です。Wazuh Manager は動いています（再起動 0）。

## 2.2　どこで壊れているか

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH RULE XML VALIDATION DIAGNOSTIC ====="

python3 - <<'PY'
import xml.etree.ElementTree as ET
from pathlib import Path

base = Path("/var/ossec/etc/rules")
files = [
    base / "local_rules.xml",
    *sorted(base.glob("local_rules.xml.backup-*"))
]

for p in files:
    if not p.is_file():
        continue

    print(f"\nFILE={p.name}")
    try:
        ET.parse(p)
        print("XML_STATUS=VALID")
    except ET.ParseError as e:
        print("XML_STATUS=INVALID")
        print(f"ERROR_TYPE={type(e).__name__}")
        print(f"ERROR_POSITION_LINE={e.position[0]}")
        print(f"ERROR_POSITION_COLUMN={e.position[1]}")
        print(f"ERROR_MESSAGE={str(e).split(':')[0]}")
    except Exception as e:
        print(f"XML_STATUS=CHECK_ERROR TYPE={type(e).__name__}")
PY

echo
echo "--- 2. File metadata and hashes ---"
find /var/ossec/etc/rules -maxdepth 1 -type f \
  \( -name 'local_rules.xml' -o -name 'local_rules.xml.backup-*' \) \
  -exec stat -c '%A %a %U:%G %s %n' {} \; \
  -exec sha256sum {} \;

echo
echo "--- 3. Wazuh manager current health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "READ_ONLY_DIAGNOSTIC=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

- いまの `local_rules.xml` は21行目で XML の読み取りに失敗する
- `backup-pre-reload` はいまのファイルと SHA256 が同じ
- ほかの複数の控えも同じ21行目で失敗する
- `backup-20261118-062100` は XML として正常

## 2.3　作りを調べる

> **実行先：VM 220**

```bash
echo "===== VM220: LOCAL RULES XML STRUCTURE AND LOAD STATUS ====="

echo
echo "--- 1. Current local_rules.xml with line numbers ---"
nl -ba /var/ossec/etc/rules/local_rules.xml | sed -n '1,45p'

echo
echo "--- 2. Known valid baseline backup ---"
nl -ba /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100

echo
echo "--- 3. Wazuh log references to local rules and XML errors ---"
if [ -f /var/ossec/logs/ossec.log ]; then
    grep -iE 'local_rules|xml|rule.*error|error.*rule|duplicate rule' \
      /var/ossec/logs/ossec.log | tail -60
else
    echo "WAZUH_OSSEC_LOG_NOT_FOUND"
fi

echo
echo "--- 4. Manager service journal errors ---"
journalctl -u wazuh-manager.service -n 80 --no-pager \
  | grep -iE 'error|warning|rule|xml|decoder' \
  | tail -40 || true

echo
echo "--- 5. Manager runtime health ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p NRestarts -p Result

echo
echo "READ_ONLY_INSPECTION=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

いまのファイルは、次のように**最上位の要素が2つある**作りでした。

```xml
<group name="local,syslog,sshd,">
    ...
</group>

<group name="local,postgresql,">
    ...
</group>
```

XML の文書にはルートの要素が1つ要ります。19行目で最初のルートの要素が閉じたあと、21行目で別のルートの要素が始まるため、読み取りのエラーになります。

> **実行先：VM 220**

```bash
echo "===== VM220: COMPLETE LOCAL RULES STRUCTURE INVENTORY ====="

echo
echo "--- 1. Remaining rules file ---"
nl -ba /var/ossec/etc/rules/local_rules.xml | sed -n '40,140p'

echo
echo "--- 2. Rule IDs and group declarations ---"
grep -nE '<group|</group>|<rule |</rule>|<if_sid>|<if_matched_sid>|<description>' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 3. Duplicate rule IDs ---"
grep -oE '<rule[^>]*id="[0-9]+"' \
  /var/ossec/etc/rules/local_rules.xml \
  | sed -E 's/.*id="([0-9]+)"/\1/' \
  | sort | uniq -cd

echo
echo "--- 4. Known valid backup rule IDs ---"
grep -oE '<rule[^>]*id="[0-9]+"' \
  /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100 \
  | sed -E 's/.*id="([0-9]+)"/\1/'

echo
echo "--- 5. File integrity metadata ---"
stat -c '%A %a %U:%G %s %n' \
  /var/ossec/etc/rules/local_rules.xml \
  /var/ossec/etc/rules/local_rules.xml.backup-20261118-062100

echo
echo "READ_ONLY_STRUCTURE_AUDIT=YES"
echo "RULE_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| ルール | 用途 | Level |
|---|---|---:|
| 100001 | SSH の認証の失敗 | 5 |
| 100100 | PostgreSQL の JSON のイベントの基 | 0 |
| 100101 | PostgreSQL の認証の失敗 | 8 |
| 100106 | 同じ IP からの認証の失敗が5回 | 12 |
| 100102 | PostgreSQL の FATAL | 10 |
| 100103 | PostgreSQL の ERROR | 7 |
| 100104 | PostgreSQL の WARNING | 4 |
| 100105 | PostgreSQL の PANIC | 12 |

ルールの ID の重なりはありません。

# 第3章　直した候補を作る

## 3.1　直し方

Wazuh の資料では、ルールのファイルのグループは1つの `<group>` で囲み、ルールごとの分類は各ルールの中の `<group>` で付けます。いまの分類（SSH と PostgreSQL）を保つため、次の形にします。

```xml
<group name="local,">
  <rule id="100001" level="5">
    ...
    <group>syslog,sshd,authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>
  </rule>

  <rule id="100100" level="0">
    ...
    <group>postgresql,</group>
  </rule>

  <!-- PostgreSQLの残り6ルールもここに配置 -->
</group>
```

また、ルール 100106 には次の要素がありました。

```xml
<same_source_ip />
```

`<same_source_ip />` は古い名前ですが、いまの Wazuh でも `<same_srcip />` の別名として動きます。変える必要はありませんが、新しい `<same_srcip />` にそろえ、検知の条件は変えません。


## 3.2　候補のファイルを作る

本番のファイルは変えず、`/tmp` に候補を作り、XML の構文・8つのルールの ID・グループの分類・`same_srcip` を確かめます。

> **実行先：VM 220**

```bash
set -euo pipefail

SOURCE=/var/ossec/etc/rules/local_rules.xml
CANDIDATE=/tmp/local_rules.xml.candidate-20261124

echo "===== VM220: BUILD AND VALIDATE REPAIRED RULES CANDIDATE ====="

test -f "$SOURCE"
test ! -e "$CANDIDATE"

python3 - "$SOURCE" "$CANDIDATE" <<'PY'
import sys
from pathlib import Path

src = Path(sys.argv[1])
dst = Path(sys.argv[2])
s = src.read_text()

def replace_once(old, new, label):
    global s
    count = s.count(old)
    if count != 1:
        raise SystemExit(f"ABORT: {label}: expected 1 occurrence, found {count}")
    s = s.replace(old, new, 1)

replace_once(
    '<group name="local,syslog,sshd,">',
    '<group name="local,">',
    'root group'
)

replace_once(
    '</group>\n\n<group name="local,postgresql,">',
    '',
    'merge top-level groups'
)

replace_once(
    '<group>authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>',
    '<group>syslog,sshd,authentication_failed,pci_dss_10.2.4,pci_dss_10.2.5,</group>',
    'SSH group preservation'
)

replace_once(
    '<description>PostgreSQL sanitized JSON event base rule</description>',
    '<description>PostgreSQL sanitized JSON event base rule</description>\n    <group>postgresql,</group>',
    'PostgreSQL base group preservation'
)

replace_once(
    '<same_source_ip />',
    '<same_srcip />',
    'same source IP syntax'
)

dst.write_text(s)
print("CANDIDATE_CREATED=" + str(dst))
PY

echo
echo "--- 1. XML parse ---"
python3 - "$CANDIDATE" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
print("XML_PARSE=VALID")
print("ROOT_TAG=" + root.tag)
print("ROOT_GROUP_NAME=" + root.attrib.get("name", ""))
rules = root.findall("rule")
print("RULE_COUNT=" + str(len(rules)))
print("RULE_IDS=" + ",".join(r.attrib["id"] for r in rules))
PY

echo
echo "--- 2. Group and correlation syntax ---"
grep -nE '<group|</group>|same_srcip|same_source_ip' "$CANDIDATE"

echo
echo "--- 3. Candidate integrity ---"
sha256sum "$SOURCE" "$CANDIDATE"
stat -c '%s bytes %a %n' "$SOURCE" "$CANDIDATE"

echo
echo "CANDIDATE_VALIDATION_COMPLETE=YES"
echo "PRODUCTION_RULES_MODIFIED=NO"
echo "WAZUH_MANAGER_RESTARTED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| XML の構文 | 正しい |
| ルールの数 | 8件（ID はすべて同じ） |
| ルートの要素 | `<group>` が1つ |
| SSH・PostgreSQL の分類 | 各ルールの中に移した |
| ルール 100106 | `<same_srcip />` |
| 本番のファイル | SHA256 は元のまま |
| Wazuh Manager | 再起動していない |

XML として正しいことと、Wazuh がルールとして受け入れることは別です。次の第68部で、本番に置かずに Wazuh で確かめます。

# おわりに

第67部で、VM 220 の Wazuh の側を調べ、ローカルのルールのファイルの壊れを見つけました。

| 項目 | 結果 |
|---|---|
| Wazuh Manager | エージェントを受け入れる構成（1514・1515） |
| Relay | アラートを読むだけ（POST は `405`）。FSS の結果を入れる口には使えない |
| `local_rules.xml` | 最上位の `<group>` が2つあり、XML として壊れていた |
| 候補 | `/tmp/local_rules.xml.candidate-20261124`（ルート1つ、8ルール、分類を保つ、`<same_srcip />`） |
| 本番 | まだ変えていない |
