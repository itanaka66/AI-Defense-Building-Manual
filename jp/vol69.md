---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第69部　直したルールを本番に入れる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第69部で、第3巻の最後の部です。第68部で、直した `local_rules.xml` の候補を隔離した環境で確かめました。ここでは本番に入れます。

1. いまの `local_rules.xml` を控え、候補と一度に置き換える
2. 本番の設定で `wazuh-analysisd -t` を行う
3. `wazuh-logtest` で、PostgreSQL のルールが期待どおりに発火するかを試す
4. Wazuh Manager の reload が何をするかを調べ、1回だけ行って、ルールを読み込ませる

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）

# 第1章　本番のファイルを置き換える

## 1.1　置き換える

いまの `local_rules.xml` を属性・権限ごと控え、確かめた候補と一度に置き換えます。Manager の再起動・reload、そのほかの設定の変更はしません。

> **実行先：VM 220**

```bash
set -euo pipefail

PRODUCTION=/var/ossec/etc/rules/local_rules.xml
CANDIDATE=/tmp/wazuh-rule-validation-20261124/etc/rules/local_rules.xml
BACKUP=/var/ossec/etc/rules/local_rules.xml.backup-pre-repair-20261124
TEMP=/var/ossec/etc/rules/.local_rules.xml.replacement-20261124

EXPECTED_OLD=8c78cf3147f9f81f7610d8ad1da8e1bef7a174ffd885e036abf70c76df65f8c8
EXPECTED_NEW=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b

echo "===== VM220: AUTHORISED LOCAL RULES PRODUCTION REPLACEMENT ====="

test "$(id -u)" -eq 0
test -f "$PRODUCTION"
test -f "$CANDIDATE"
test ! -e "$BACKUP"
test ! -e "$TEMP"

echo
echo "--- 1. Verify source hashes ---"
test "$(sha256sum "$PRODUCTION" | awk '{print $1}')" = "$EXPECTED_OLD"
test "$(sha256sum "$CANDIDATE" | awk '{print $1}')" = "$EXPECTED_NEW"
echo "SOURCE_HASHES=PASS"

echo
echo "--- 2. Create metadata-preserving backup ---"
cp -a "$PRODUCTION" "$BACKUP"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = "$EXPECTED_OLD"
echo "BACKUP_CREATED=$BACKUP"
echo "BACKUP_HASH=PASS"

echo
echo "--- 3. Install validated candidate atomically ---"
install -o wazuh -g wazuh -m 660 "$CANDIDATE" "$TEMP"
test "$(sha256sum "$TEMP" | awk '{print $1}')" = "$EXPECTED_NEW"
mv -T "$TEMP" "$PRODUCTION"

echo
echo "--- 4. Verify production replacement ---"
stat -c '%A %U:%G %a %n' "$PRODUCTION" "$BACKUP"
sha256sum "$PRODUCTION" "$BACKUP"
test "$(sha256sum "$PRODUCTION" | awk '{print $1}')" = "$EXPECTED_NEW"
test "$(sha256sum "$BACKUP" | awk '{print $1}')" = "$EXPECTED_OLD"

python3 - "$PRODUCTION" <<'PY'
import sys
import xml.etree.ElementTree as ET

root = ET.parse(sys.argv[1]).getroot()
rules = root.findall(".//rule")
ids = [r.get("id") for r in rules]

assert root.tag == "group"
assert len(ids) == 8
assert len(ids) == len(set(ids))

print("PRODUCTION_XML_PARSE=PASS")
print("PRODUCTION_RULE_COUNT=" + str(len(ids)))
print("PRODUCTION_RULE_IDS=" + ",".join(ids))
PY

echo
echo "PRODUCTION_REPLACEMENT=PASS"
echo "BACKUP_PRESERVED=YES"
echo "WAZUH_MANAGER_RESTARTED=NO"
echo "WAZUH_MANAGER_RELOADED=NO"
```

| 項目 | 結果 |
|---|---|
| 新しい `local_rules.xml` | 候補と同じ SHA256 |
| 古いファイル | 控えに完全に保存 |
| 所有者・権限 | `wazuh:wazuh`・`660` |
| XML の読み取り | 合格 |
| ルールの ID | 8つとも残っている |

## 1.2　本番の設定で検査する

> **実行先：VM 220**

```bash
set -uo pipefail

PRODUCTION=/var/ossec/etc/rules/local_rules.xml
EXPECTED=57fd6e21310ae595ef7e48e34f22f22f2087cde099b32aa87df249c932af3b8b

echo "===== VM220: PRODUCTION WAZUH ANALYSISD CONFIGURATION TEST ====="

echo
echo "--- 1. Manager state before test ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

PID_BEFORE=$(systemctl show wazuh-manager.service -p MainPID --value)
RESTARTS_BEFORE=$(systemctl show wazuh-manager.service -p NRestarts --value)

echo
echo "--- 2. Verify production rules hash ---"
ACTUAL=$(sha256sum "$PRODUCTION" | awk '{print $1}')
echo "PRODUCTION_RULES_SHA256=$ACTUAL"
test "$ACTUAL" = "$EXPECTED"
echo "PRODUCTION_RULES_HASH=PASS"

echo
echo "--- 3. Run Wazuh analysisd configuration test ---"
/var/ossec/bin/wazuh-analysisd -t
TEST_STATUS=$?
echo "ANALYSISD_TEST_EXIT=$TEST_STATUS"

echo
echo "--- 4. Manager state after test ---"
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

PID_AFTER=$(systemctl show wazuh-manager.service -p MainPID --value)
RESTARTS_AFTER=$(systemctl show wazuh-manager.service -p NRestarts --value)

echo
echo "--- 5. Compare manager process state ---"
echo "MAINPID_BEFORE=$PID_BEFORE"
echo "MAINPID_AFTER=$PID_AFTER"
echo "NRESTARTS_BEFORE=$RESTARTS_BEFORE"
echo "NRESTARTS_AFTER=$RESTARTS_AFTER"

if [ "$TEST_STATUS" -eq 0 ]; then
  echo "PRODUCTION_ANALYSISD_TEST=PASS"
else
  echo "PRODUCTION_ANALYSISD_TEST=FAIL"
fi

if [ "$PID_BEFORE" = "$PID_AFTER" ] && [ "$RESTARTS_BEFORE" = "$RESTARTS_AFTER" ]; then
  echo "MANAGER_PROCESS_UNCHANGED=YES"
else
  echo "MANAGER_PROCESS_UNCHANGED=NO"
fi

echo "MANAGER_RESTART_OR_RELOAD_REQUESTED=NO"
exit 0
```

本番の `wazuh-analysisd -t` は終了コード `0` で、直した `local_rules.xml` を含む本番の設定の全体が Wazuh の検査を通りました。

## 1.3　動いているプロセス

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== VM220: WAZUH MANAGER LIVE PROCESS VERIFICATION ====="

echo
echo "--- 1. systemd service status ---"
systemctl status wazuh-manager.service --no-pager -l

echo
echo "--- 2. Actual Wazuh manager processes ---"
pgrep -a -f 'wazuh-(analysisd|remoted|logcollector|db|modulesd)' || true

echo
echo "--- 3. Service properties ---"
systemctl show wazuh-manager.service \
  -p Type -p ActiveState -p SubState -p MainPID \
  -p ControlPID -p ExecMainPID -p NRestarts -p Result

echo
echo "--- 4. Recent manager log entries ---"
tail -60 /var/ossec/logs/ossec.log

echo
echo "READ_ONLY_AUDIT=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

`wazuh-manager.service` は `active (running)`、`wazuh-analysisd` は PID `1721` で動いていました。動いているプロセスに新しいルールが読み込まれたかは、まだわかりません。

# 第2章　ルールの動きを試す

`wazuh-logtest` で、試験用のイベントを1件ずつ入れます。実際の PostgreSQL のログやほかのシステムには影響しません（IP アドレスは文書用の `192.0.2.10` を使います）。

## 2.1　認証の失敗（100101）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL AUTH FAILURE RULE TEST ====="

echo
echo "--- 1. Confirm rule file ---"
grep -n -A12 -B2 '<rule id="100101"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit one synthetic JSON event to wazuh-logtest ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_AUTH_FAILURE","srcip":"192.0.2.10"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "LOGTEST_INPUT_COMPLETE=YES"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

デコーダーは `json`、ルール `100101`、Level `8` でした。

## 2.2　ブルートフォース（100106）

同じ IP から5回続けて入れます。

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL BRUTE FORCE CORRELATION TEST ====="

EVENT='{"event":"POSTGRESQL_AUTH_FAILURE","srcip":"192.0.2.10"}'

echo
echo "--- 1. Submit five events in one logtest session ---"
for i in 1 2 3 4 5; do
  printf '%s\n' "$EVENT"
done | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100106"
echo "EXPECTED_LEVEL=12"
echo "EXPECTED_FREQUENCY=5"
echo "EXPECTED_SOURCE_IP=192.0.2.10"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

| 回 | ルール・Level |
|---|---|
| 1〜4回目 | 100101・8 |
| 5回目 | 100106・12（frequency 5、MITRE ATT&CK T1110 Brute Force） |

## 2.3　PANIC（100105）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL PANIC RULE TEST ====="

echo
echo "--- 1. Confirm PANIC rule definition ---"
grep -n -A8 -B2 '<rule id="100105"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic PANIC event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_PANIC","srcip":"192.0.2.20"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100105"
echo "EXPECTED_LEVEL=12"
echo "EXPECTED_EVENT=POSTGRESQL_PANIC"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

## 2.4　FATAL（100102）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL FATAL RULE TEST ====="

echo
echo "--- 1. Confirm FATAL rule definition ---"
grep -n -A7 -B2 '<rule id="100102"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic FATAL event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_FATAL","srcip":"192.0.2.30"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100102"
echo "EXPECTED_LEVEL=10"
echo "EXPECTED_EVENT=POSTGRESQL_FATAL"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

## 2.5　ERROR（100103）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL ERROR RULE TEST ====="

echo
echo "--- 1. Confirm ERROR rule definition ---"
grep -n -A7 -B2 '<rule id="100103"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic ERROR event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_ERROR","srcip":"192.0.2.31"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100103"
echo "EXPECTED_LEVEL=7"
echo "EXPECTED_EVENT=POSTGRESQL_ERROR"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

## 2.6　WARNING（100104）

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POSTGRESQL WARNING RULE TEST ====="

echo
echo "--- 1. Confirm WARNING rule definition ---"
grep -n -A7 -B2 '<rule id="100104"' \
  /var/ossec/etc/rules/local_rules.xml

echo
echo "--- 2. Submit synthetic WARNING event ---"
printf '%s\n' \
  '{"event":"POSTGRESQL_WARNING","srcip":"192.0.2.32"}' \
  | /var/ossec/bin/wazuh-logtest

echo
echo "EXPECTED_RULE=100104"
echo "EXPECTED_LEVEL=4"
echo "EXPECTED_EVENT=POSTGRESQL_WARNING"
echo "PRODUCTION_DATABASE_TOUCHED=NO"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

| ルール | イベント | Level | 結果 |
|---|---|---:|---|
| 100101 | 認証の失敗 | 8 | 合格 |
| 100106 | 同じ IP から5回の認証の失敗 | 12 | 合格 |
| 100105 | PANIC | 12 | 合格 |
| 100102 | FATAL | 10 | 合格 |
| 100103 | ERROR | 7 | 合格 |
| 100104 | WARNING | 4 | 合格 |

# 第3章　Wazuh Manager に読み込ませる

## 3.1　reload が何をするか

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: WAZUH RULE RELOAD MECHANISM DISCOVERY ====="

echo
echo "--- 1. wazuh-control reload references ---"
grep -n -i -C 4 'reload' /var/ossec/bin/wazuh-control || true

echo
echo "--- 2. wazuh-control usage ---"
/var/ossec/bin/wazuh-control -h 2>&1 | head -80

echo
echo "--- 3. Current manager service state ---"
systemctl status wazuh-manager --no-pager -l | head -35

echo
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
echo "CONFIG_CHANGED=NO"
```

```bash
set -uo pipefail

echo "===== VM220: WAZUH RELOAD IMPLEMENTATION INSPECTION ====="

echo
echo "--- 1. Reload branch ---"
sed -n '620,690p' /var/ossec/bin/wazuh-control

echo
echo "--- 2. Reload-related function definitions ---"
grep -n -E '^[[:space:]]*(reload_service|restart_service|is_systemd)\(\)' \
  /var/ossec/bin/wazuh-control || true

echo
echo "--- 3. Reload-related systemd units ---"
grep -R -n -i 'ExecReload\|reload' \
  /usr/lib/systemd/system/wazuh-manager.service \
  /lib/systemd/system/wazuh-manager.service 2>/dev/null || true

echo
echo "READ_ONLY_INSPECTION=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

systemd のユニットには次の `ExecReload` がありました。

```text
ExecReload=/usr/bin/env /var/ossec/bin/wazuh-control reload
```

> **実行先：VM 220**

```bash
echo "===== VM220: WAZUH RELOAD IMPLEMENTATION ====="

echo
echo "--- 1. Reload branch ---"
sed -n '640,675p' /var/ossec/bin/wazuh-control

echo
echo "--- 2. Reload function definitions ---"
grep -n -E 'reload_service|restart_service|is_systemd' \
  /var/ossec/bin/wazuh-control | head -60

echo
echo "--- 3. Script permissions ---"
stat -c '%A %U:%G %n' /var/ossec/bin/wazuh-control

echo
echo "READ_ONLY_INSPECTION=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

`wazuh-control` の reload は、次のように、`wazuh-execd` を除いて `restart_service` を呼びます。

```bash
reload)
    DAEMONS=$(echo $DAEMONS | sed 's/wazuh-execd//')
    ...
    restart_service
    ;;
```

`.restart` の印を作り、`testconfig` で設定を確かめ、対象のデーモンを止めてから起動し、印を消します。`wazuh-analysisd`・`wazuh-remoted`（エージェントの通信）・`wazuh-logcollector`・`wazuh-modulesd`・`wazuh-db`・`wazuh-authd` などが止まって起動し直すので、**ルールだけを読み直すのではなく、Manager の広い範囲のデーモンの再起動**です。エージェントとの通信にも一時的に影響します。

## 3.2　reload の前の状態を記録する

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: PRE-ACTIVATION BASELINE ====="

echo
echo "--- 1. Manager service state ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p NRestarts -p ActiveEnterTimestamp

echo
echo "--- 2. Active Wazuh agents ---"
/var/ossec/bin/agent_control -l

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Current local rules hash ---"
sha256sum /var/ossec/etc/rules/local_rules.xml

echo
echo "BASELINE_ONLY=YES"
echo "MANAGER_RESTARTED=NO"
echo "MANAGER_RELOADED=NO"
```

| 項目 | 状態 |
|---|---|
| Wazuh Manager | `active (running)`、NRestarts 0 |
| Analysisd | PID `1721` |
| エージェント | 4台すべて Active |
| `local_rules.xml` | 直したあとの SHA256 と一致 |

## 3.3　reload を1回行う

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: APPROVED WAZUH MANAGER RELOAD ====="

echo
echo "--- 1. Execute approved reload ---"
systemctl reload wazuh-manager
RELOAD_EXIT=$?
echo "RELOAD_EXIT_STATUS=$RELOAD_EXIT"

echo
echo "--- 2. Manager service state ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p NRestarts -p ActiveEnterTimestamp

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Agent connectivity ---"
/var/ossec/bin/agent_control -l

echo
echo "MANAGER_RELOAD_REQUESTED=YES"
echo "MANAGER_RESTARTED_BY_OPERATOR=NO"
```

reload は終了コード `0` で、Manager は `active (running)`、`wazuh-analysisd` は PID `1721` から `60112`（新しいプロセス）に変わり、NRestarts は 0 のままでした。直後は、エージェント 002（`lxc-prometheus`）が `Pending` でした。

## 3.4　エージェントとルールの状態

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POST-RELOAD AGENT AND RULE STATUS ====="

sleep 15

echo
echo "--- 1. Manager service ---"
systemctl is-active wazuh-manager
systemctl show wazuh-manager -p NRestarts -p ActiveState -p SubState

echo
echo "--- 2. Agent connectivity ---"
/var/ossec/bin/agent_control -l

echo
echo "--- 3. Analysisd process ---"
pgrep -a -x wazuh-analysisd || true

echo
echo "--- 4. Recent Wazuh manager errors ---"
grep -iE 'error|critical|invalid|failed|local_rules' \
  /var/ossec/logs/ossec.log | tail -40 || true

echo
echo "READ_ONLY_CHECK=YES"
```

エージェント 002 も Active に戻り、4台すべて正常で、Manager のエラーのログもありませんでした。

## 3.5　ルールの読み込みの記録

> **実行先：VM 220**

```bash
set -uo pipefail

echo "===== VM220: POST-RELOAD RULE LOADING LOG ====="

echo
echo "--- 1. Analysisd startup and rule loading messages ---"
grep -iE 'analysisd|rules loaded|loaded.*rules|rules.*loaded|loading.*rule' \
  /var/ossec/logs/ossec.log | tail -60

echo
echo "--- 2. Current analysisd process start time ---"
ps -p "$(pgrep -xo wazuh-analysisd)" \
  -o pid=,lstart=,etime=,stat=

echo
echo "--- 3. Production rules file identity ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' \
  /var/ossec/etc/rules/local_rules.xml
sha256sum /var/ossec/etc/rules/local_rules.xml

echo
echo "READ_ONLY_VERIFICATION=YES"
echo "MANAGER_RESTARTED_BY_OPERATOR=NO"
```

```text
2026/11/24 05:03:40 wazuh-analysisd:
INFO: Total rules enabled: '8461'

2026/11/24 05:03:40 wazuh-analysisd:
INFO: Started (pid: 60112).
```

新しい `wazuh-analysisd`（PID `60112`）が起動し、ルールを読み込んだことが記録されていました。

# おわりに

第69部で、直したローカルのルールを本番に入れ、Wazuh Manager に読み込ませました。

| 項目 | 結果 |
|---|---|
| `local_rules.xml` | 直したものに置き換えた（古いものは控えた）。`wazuh:wazuh`・`660` |
| 本番の検査 | `wazuh-analysisd -t` が `0` |
| ルールの試験 | 100101・100106・100105・100102・100103・100104 すべて合格 |
| reload | 1回（`wazuh-execd` 以外のデーモンを再起動）。analysisd は新しいプロセス、エージェント4台は Active |
| ルールの読み込み | `Total rules enabled: '8461'` |

> **運用の注意：** Wazuh Manager の reload は、エージェントの通信を含む広い範囲のデーモンを再起動します。行う前に状態を記録し、行ったあとにエージェントが Active に戻ったことを確かめます。

第3巻はここまでです。第4巻（第70部〜）では、AI Defense Manager の上に、AI 防御のエージェントを作り始めます。
