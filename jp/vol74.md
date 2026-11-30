---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第74部　止まっていた Wazuh Manager を起動し直す"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第74部です。第73部の最後に、VM 230 から Relay を通して取得したイベントが、直近24時間で0件でした。ここでは、その原因を調べて直します。

1. Indexer に直接問い合わせ、Relay ではなく Indexer の側にイベントが無いことを確かめる
2. Wazuh Manager が `failed`（起動に失敗した状態）で止まっていることを見つける
3. 失敗の場所が Wazuh API（`wazuh-apid`）の起動であることを突き止め、ログ・設定・依存パッケージ・OOM を順に確かめる
4. 実際のプロセスが無いのに残っている PID ファイルや、別のプロセス（Indexer）に再利用された PID を指す PID ファイルを見つけ、PID ファイルだけを消す
5. API を単体で試しに動かしてから、Wazuh Manager を1回だけ起動する
6. アラートが再び作られ、VM 230 まで届くことを確かめる

イベントの本文・IP アドレス・認証情報は表示しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root。`ag` でログインしたときは `sudo -i` で root になる）
  - **VM 230**：ai-defense-manager

> **注意：** この部の調べる手順の多くは、`/var/ossec/bin/wazuh-control` や `/var/ossec/var/run` を読むので、root で実行してください。`ag` のまま実行すると、権限が足りずに途中で止まります。また、長い確認を一度に貼り付けると、端末で入力が混ざることがありました。そのときは、確認を小さく分けて実行してください。

# 第1章　イベントが0件の原因を切り分ける

## 1.1　Indexer の検索の作り

> **実行先：VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. RELAY INDEXER QUERY IMPLEMENTATION ====="
sed -n '220,280p' relay.py

echo
echo "===== 2. RELAY ALERT RESPONSE SHAPE ====="
sed -n '180,225p' relay.py

echo
echo "===== 3. INDEXER CONNECTION SETTINGS (NAMES ONLY) ====="
grep -nE 'INDEXER_URL|INDEXER_HOST|INDEXER_PORT|INDEXER_INDEX|INDEXER_AUTH|INDEXER_TLS|requests\.|urllib3|httpx|opensearch' relay.py \
  | sed -E 's/(INDEXER_AUTH|INDEXER_PASSWORD|API_TOKEN)/[SECRET_VARIABLE]/g'

echo
echo "===== SOURCE INSPECTION COMPLETE ====="
```

Relay は、VM 220 の中の `https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search` に対し、`timestamp` が指定した時間の内にあるイベントを検索しています。

> **実行先：VM 220**

```bash
set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. CREDENTIAL FILE NAMES (NOT CONTENTS) ====="
python3 - <<'PY'
import ast
from pathlib import Path

tree = ast.parse(Path("relay.py").read_text())
for node in ast.walk(tree):
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
        if node.func.id == "credential" and node.args:
            arg = node.args[0]
            if isinstance(arg, ast.Constant) and isinstance(arg.value, str):
                print(f"CREDENTIAL_NAME={arg.value}")
            else:
                print("CREDENTIAL_NAME=<dynamic>")
PY

echo
echo "===== 2. INDEXER QUERY BUILDER ====="
sed -n '195,245p' relay.py

echo
echo "===== 3. INDEXER CREDENTIAL DIRECTORY METADATA ====="
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
CRED_DIR="$(tr '\0' '\n' < "/proc/$PID/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p')"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
  find "$CRED_DIR" -maxdepth 1 -type f -printf 'CREDENTIAL_FILE=%f MODE=%m SIZE=%s\n' | sort
else
  echo "CREDENTIAL_DIRECTORY_UNAVAILABLE"
fi

echo
echo "===== READ-ONLY INSPECTION COMPLETE ====="
```

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. RELAY SYSTEMD UNIT CREDENTIAL MAPPINGS ====="
systemctl cat ai-defense-relay.service |
  sed -E \
    -e 's/(LoadCredentialEncrypted?=)[^: ]+:[^ ]+/\1[CREDENTIAL_MAPPING_REDACTED]/g' \
    -e 's/(Environment=).*$/\1[REDACTED]/'

echo
echo "===== 2. SYSTEMD CREDENTIAL SOURCE METADATA ====="
systemctl show ai-defense-relay.service \
  -p FragmentPath -p DropInPaths -p User -p Group \
  -p LoadCredential -p LoadCredentialEncrypted --no-pager |
  sed -E 's/(LoadCredentialEncrypted?=).*/\1[REDACTED]/'

echo
echo "===== 3. CREDENTIAL SOURCE FILE EXISTENCE ====="
for f in /etc/credstore /etc/credstore.encrypted; do
  if [ -d "$f" ]; then
    find "$f" -maxdepth 1 -type f \
      \( -name '*relay*' -o -name '*indexer*' \) \
      -printf '%p OWNER=%u:%g MODE=%m SIZE=%s\n'
  fi
done

echo
echo "===== CREDENTIAL MAPPING INSPECTION COMPLETE ====="
```

Relay は、読み取り専用のアカウント `ai-defense-reader` と専用の CA 証明書を使って Indexer につないでいます。

## 1.2　Indexer に直接問い合わせる

Relay と同じ認証情報・TLS の検証を使い、一時的な systemd の実行単位から Indexer を検索します。設定やファイルは変えず、検索の API だけを使います。

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== INDEXER DIRECT READ-ONLY QUERY: LAST 24 HOURS ====="

systemd-run --quiet --wait --pipe --collect \
  --property=User=ai-defense-relay \
  --property=Group=ai-defense-relay \
  --property=LoadCredential=relay-token:/etc/credstore/ai-defense-relay-token \
  --property=LoadCredential=indexer-password:/etc/credstore/ai-defense-indexer-password \
  --property=LoadCredential=indexer-ca:/etc/credstore/ai-defense-indexer-ca \
  /usr/bin/python3 -c '
import os, json, ssl, base64, urllib.request, urllib.error
from pathlib import Path

d = Path(os.environ["CREDENTIALS_DIRECTORY"])
password = (d / "indexer-password").read_text().strip()
auth = "Basic " + base64.b64encode(
    ("ai-defense-reader:" + password).encode()
).decode()

query = {
    "size": 100,
    "track_total_hits": True,
    "sort": [{"timestamp": {"order": "desc"}}],
    "_source": [
        "timestamp", "rule.id", "rule.level", "rule.description",
        "rule.groups", "decoder.name", "agent.id", "agent.name",
        "data.srcip", "data.dstip"
    ],
    "query": {"range": {"timestamp": {"gte": "now-1440m"}}}
}

req = urllib.request.Request(
    "https://127.0.0.1:9200/wazuh-alerts-4.x-*/_search",
    data=json.dumps(query).encode(),
    headers={
        "Authorization": auth,
        "Content-Type": "application/json",
        "Accept": "application/json"
    },
    method="POST"
)

try:
    ctx = ssl.create_default_context(cafile=str(d / "indexer-ca"))
    with urllib.request.urlopen(req, context=ctx, timeout=15) as r:
        payload = json.loads(r.read())
        hits = payload.get("hits", {}).get("hits", [])
        total = payload.get("hits", {}).get("total", 0)
        if isinstance(total, dict):
            total = total.get("value", 0)

    def has_path(source, path):
        value = source
        for key in path.split("."):
            if not isinstance(value, dict) or key not in value:
                return False
            value = value[key]
        return value is not None and value != ""

    sources = [
        h.get("_source", {}) for h in hits
        if isinstance(h, dict) and isinstance(h.get("_source"), dict)
    ]

    print("INDEXER_HTTP=200")
    print(f"TOTAL_MATCHES={total}")
    print(f"RETURNED_HITS={len(sources)}")
    for field in ("agent.name", "data.srcip", "data.dstip"):
        count = sum(has_path(s, field) for s in sources)
        print(f"{field.replace(chr(46), chr(95)).upper()}_PRESENT={count}")

except urllib.error.HTTPError as e:
    print(f"INDEXER_HTTP={e.code}")
    print("INDEXER_QUERY=FAILED")
except Exception as e:
    print("INDEXER_QUERY=FAILED")
    print(f"ERROR_TYPE={type(e).__name__}")
'

echo
echo "===== DIRECT INDEXER QUERY COMPLETE ====="
```

| 確認した項目 | 結果 |
|---|---|
| Indexer への HTTPS・認証 | 成功（HTTP 200） |
| 直近24時間の検索の結果 | 0件 |

Relay の変換ではなく、**Indexer の検索の対象にイベントが無いこと**が直接の原因でした。

## 1.3　Wazuh Manager が止まっている

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH MANAGER SERVICE STATUS ====="
systemctl show wazuh-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== 2. INDEXER SERVICE STATUS ====="
systemctl show wazuh-indexer.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts --no-pager

echo
echo "===== 3. WAZUH LOG FILE METADATA ====="
for f in \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log \
  /var/ossec/logs/ossec.log
do
  if [ -e "$f" ]; then
    stat -c 'FILE=%n SIZE=%s MODIFIED=%y OWNER=%U:%G' "$f"
  else
    echo "MISSING=$f"
  fi
done

echo
echo "===== 4. INDEXER OUTPUT CONFIGURATION LOCATIONS ====="
grep -nE 'indexer|<indexer>|<enabled>|<hosts>|<ssl>|<json>' \
  /var/ossec/etc/ossec.conf \
  | sed -E 's/(password|username|certificate|key)([^<]*<)[^<]*(<\/)/\1\2[REDACTED]\3/Ig' \
  | head -80

echo
echo "===== SERVICE AND LOG METADATA CHECK COMPLETE ====="
```

**Wazuh Manager が `failed` の状態でした。** Indexer は `active (running)` です。`alerts.json` と `alerts.log` の最後の更新は11月24日 20:41 UTC で、それ以後アラートが作られていませんでした。

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH MANAGER FAILURE DETAILS ====="
systemctl show wazuh-manager.service \
  -p Result -p ExecMainCode -p ExecMainStatus \
  -p ActiveState -p SubState -p InactiveEnterTimestamp \
  -p ExecMainStartTimestamp -p NRestarts --no-pager

echo
echo "===== 2. SYSTEMD STATUS ====="
systemctl status wazuh-manager.service --no-pager -l || true

echo
echo "===== 3. MANAGER JOURNAL: RECENT 100 LINES ====="
journalctl -u wazuh-manager.service -n 100 --no-pager \
  -o short-iso |
  sed -E \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' \
    -e 's/(password|token|secret)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig'

echo
echo "===== 4. WAZUH LOG ERROR SUMMARY ====="
if [ -r /var/ossec/logs/ossec.log ]; then
  grep -Ei 'error|critical|fatal|failed|invalid|cannot|unable' \
    /var/ossec/logs/ossec.log | tail -60 |
    sed -E \
      -e 's/(password|token|secret)([=: ]+)[^ ]+/\1\2[REDACTED]/Ig' \
      -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' || true
fi

echo
echo "===== FAILURE DIAGNOSTIC COMPLETE ====="
```

11月24日の起動では、Manager のほかの部品は起動を進めていましたが、最後に `wazuh-apid did not start correctly` が出て、Manager 全体の起動が失敗していました。同じ失敗が複数回起きています。

# 第2章　Wazuh API の起動の失敗を調べる

## 2.1　API のログとプロセス

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH API LOG FILES ====="
find /var/ossec/logs -maxdepth 2 -type f \
  \( -iname '*api*' -o -iname '*wazuh*' \) \
  -printf '%p SIZE=%s MODIFIED=%TY-%Tm-%TdT%TH:%TM:%TS\n' |
  sort

echo
echo "===== 2. WAZUH API PROCESS STATUS ====="
pgrep -a -f 'wazuh-apid|wazuh-authd' || true

echo
echo "===== 3. API PORT STATUS ====="
ss -ltnp | grep -E '(:55000[[:space:]]|State)' || true

echo
echo "===== 4. API LOG RECENT ERRORS ====="
for f in /var/ossec/logs/api.log /var/ossec/logs/api.json; do
  if [ -r "$f" ]; then
    echo "--- $f ---"
    tail -n 80 "$f" |
      strings |
      grep -Ei 'error|critical|fatal|failed|exception|traceback|address already in use|permission denied' |
      tail -n 40 || true
  fi
done

echo
echo "===== 5. API CONFIG FILE METADATA ====="
for f in /var/ossec/api/configuration/api.yaml \
         /var/ossec/api/configuration/api.yaml.default; do
  if [ -e "$f" ]; then
    stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' "$f"
  fi
done

echo
echo "===== API DIAGNOSTIC COMPLETE ====="
```

`wazuh-apid` のプロセスは無く、API のポート `55000` も待ち受けていませんでした。`strings` は入れず、標準の `grep -a` でログを読みます。

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. API LOG: ERROR AND STARTUP MESSAGES ====="
grep -aEin \
  'error|critical|fatal|failed|exception|traceback|address already in use|permission denied|started|starting|uvicorn|bind|listen' \
  /var/ossec/logs/api.log |
  tail -n 100 |
  sed -E \
    -e 's/(password|token|secret)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g' || true

echo
echo "===== 2. API LOG LAST LINES ====="
tail -n 50 /var/ossec/logs/api.log |
  sed -E \
    -e 's/(password|token|secret)([=: ]+)[^ ,"]+/\1\2[REDACTED]/Ig' \
    -e 's/(Bearer )[A-Za-z0-9._~+\/=-]+/\1[REDACTED]/g'

echo
echo "===== 3. API SERVICE / PROCESS STATE ====="
systemctl status wazuh-manager.service --no-pager -l || true
pgrep -a -f 'wazuh-apid|uvicorn|fastapi' || true

echo
echo "===== API LOG INSPECTION COMPLETE ====="
```

API は11月24日 20:57:34 UTC までは要求を処理していました。21:01:08 UTC の Manager の起動で、`wazuh-apid: Process 1587 not used by Wazuh, removing...` と出たあと、PID 1587 が `Killed` と記録されています。API の設定の誤りやポートの競合を示すログはありませんでした。

## 2.2　PID ファイルと OOM

> **実行先：VM 220**

```bash
set -euo pipefail

echo "===== 1. WAZUH API PID FILES ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -iname '*api*' \
  -exec stat -c 'FILE=%n OWNER=%U:%G MODE=%a SIZE=%s MODIFIED=%y' {} \;

echo
echo "===== 2. API PID FILE CONTENTS (NUMERIC ONLY) ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -iname '*api*' -print0 |
while IFS= read -r -d '' f; do
  printf 'FILE=%s ' "$f"
  if [[ "$(cat "$f" 2>/dev/null)" =~ ^[0-9]+$ ]]; then
    printf 'PID=%s\n' "$(cat "$f")"
  else
    echo "CONTENT=NON_NUMERIC_OR_EMPTY"
  fi
done

echo
echo "===== 3. RELATED PROCESS STATUS ====="
ps -eo pid,ppid,user,stat,lstart,comm,args |
  grep -E '[w]azuh-apid|[w]azuh-control|[u]vicorn' || true

echo
echo "===== 4. MANAGER LOG API REFERENCES ====="
grep -aEin 'wazuh-apid|api.*(error|fail|exception)|pid.*api' \
  /var/ossec/logs/ossec.log |
  tail -n 60 || true

echo
echo "===== 5. KERNEL OOM / PROCESS KILL RECORDS ====="
journalctl -k --since '2026-11-24 20:45:00 UTC' \
  --until '2026-11-24 21:10:00 UTC' --no-pager |
  grep -Ei 'oom|out of memory|killed process|segfault|wazuh' |
  tail -n 40 || true

echo
echo "===== PID DIAGNOSTIC COMPLETE ====="
```

API の子プロセスの PID ファイルが、11月24日 07:18 の古い起動のまま残っていました。カーネルのログに OOM（メモリ不足による強制終了）の記録はありませんでした。

## 2.3　API の設定と依存パッケージ

`wazuh-apid` の `-t` は、デーモンにならずに設定ファイルを読み込んで確かめるだけの機能です。

> **実行先：VM 220**

```bash
echo "===== WAZUH API CONFIGURATION TEST ====="
sudo /var/ossec/bin/wazuh-apid -t
RC=$?
echo "API_CONFIG_TEST_EXIT=$RC"
echo "===== TEST COMPLETE ====="
```

`wazuh-apid -t` の終了コードは `0` でした。

> **実行先：VM 220**

```bash
set -u

echo "===== 1. WAZUH API VERSION ====="
/var/ossec/bin/wazuh-apid -V

echo
echo "===== 2. PYTHON DEPENDENCY IMPORT CHECK ====="
/var/ossec/framework/python/bin/python3 - <<'PY'
import importlib
import importlib.metadata

packages = [
    ("uvicorn", "uvicorn"),
    ("connexion", "connexion"),
    ("uvloop", "uvloop"),
    ("PyJWT", "jwt"),
    ("psutil", "psutil"),
    ("content-size-limit-asgi", "content_size_limit_asgi"),
]

for distribution, module in packages:
    try:
        importlib.import_module(module)
        try:
            version = importlib.metadata.version(distribution)
        except importlib.metadata.PackageNotFoundError:
            version = "version metadata unavailable"
        print(f"{distribution}: IMPORT_OK ({version})")
    except Exception as exc:
        print(f"{distribution}: IMPORT_FAILED ({type(exc).__name__}: {exc})")
PY

echo
echo "===== 3. API PATH PERMISSIONS ====="
namei -l /var/ossec/api/scripts/wazuh_apid.py
namei -l /var/ossec/logs/api.log
namei -l /var/ossec/var/run

echo
echo "===== 4. API FILE METADATA ====="
stat -c '%n | %F | %U:%G | %a | %s bytes | %y' \
  /var/ossec/api/scripts/wazuh_apid.py \
  /var/ossec/logs/api.log \
  /var/ossec/var/run

echo
echo "===== INSPECTION COMPLETE ====="
```

| 確認した項目 | 結果 |
|---|---|
| Wazuh API | 4.14.10 |
| `api.yaml` | テンプレートのまま（すべてコメント）。既定の設定で動く |
| 設定の確認（`-t`） | 終了コード `0` |
| API の主な Python の依存パッケージ | すべて import に成功 |
| API のスクリプト・ログ・実行用ディレクトリの権限 | 明らかな異常なし |
| systemd の起動の時間切れ・メモリの上限 | 失敗は起動から数秒（45秒の時間切れではない）。`MemoryMax` は無制限 |

設定ファイルの誤りや依存パッケージの欠けが主な原因である見込みは低くなりました。

# 第3章　残った PID ファイルを見つけて消す

## 3.1　PID ファイルとプロセスの照合

> **実行先：VM 220**

```bash
set -u

echo "===== 1. ADDITIONAL DAEMON LIST ====="
if [ -r /var/ossec/bin/.process_list ]; then
  grep -nE 'CDAEMONS|DAEMONS|wazuh-' /var/ossec/bin/.process_list |
    sed -E 's/(TOKEN|PASSWORD|SECRET|KEY)[^=]*=.*/\1=[REDACTED]/I' |
    head -n 100
else
  echo "PROCESS_LIST_NOT_FOUND"
fi

echo
echo "===== 2. PID FILE TO PROCESS MATCH ====="
for f in /var/ossec/var/run/wazuh-*.pid; do
  [ -f "$f" ] || continue
  name=$(basename "$f")
  pid=$(cat "$f" 2>/dev/null || true)

  if [[ "$pid" =~ ^[0-9]+$ ]]; then
    if [ -d "/proc/$pid" ]; then
      comm=$(cat "/proc/$pid/comm" 2>/dev/null || echo UNKNOWN)
      state=$(awk '/^State:/ {print $2}' "/proc/$pid/status" 2>/dev/null || echo UNKNOWN)
      cmd=$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null |
        cut -c1-180)
      printf '%s | PID=%s | EXISTS | COMM=%s | STATE=%s | CMD=%s\n' \
        "$name" "$pid" "$comm" "$state" "$cmd"
    else
      printf '%s | PID=%s | PROCESS_ABSENT\n' "$name" "$pid"
    fi
  else
    printf '%s | EMPTY_OR_INVALID_PID_FILE\n' "$name"
  fi
done

echo
echo "===== 3. API CHILD PROCESS FILES ====="
for f in /var/ossec/var/run/wazuh-apid*.pid; do
  [ -f "$f" ] || continue
  stat -c '%n | size=%s | owner=%U:%G | mode=%a' "$f"
done

echo
echo "===== 4. PID FILE INSPECTION COMPLETE ====="
```

**Wazuh の PID ファイルが、今動いている別のプロセスに再利用された PID を指していました。**

- `wazuh-authd-1633.pid` → 今は Wazuh Indexer の Java のプロセス
- `wazuh-db-1649.pid` → 今は同じく Wazuh Indexer の Java のプロセス

API の子プロセスの4件と、いくつかの Wazuh のデーモンの PID は、プロセスが存在しませんでした。

## 3.2　起動の判定の作り

> **実行先：VM 220**

```bash
echo "===== WAZUH PSTATUS IMPLEMENTATION ====="
sed -n '455,510p' /var/ossec/bin/wazuh-control
```

> **実行先：VM 220**

```bash
echo "===== WAZUH CHECKPID IMPLEMENTATION ====="
grep -n -A55 -B8 'checkpid()' /var/ossec/bin/wazuh-control

echo
echo "===== WAZUH DAEMON LIST DEFINITIONS ====="
grep -n -E '^(DAEMONS|SDAEMONS|CDAEMONS|OP_SDAEMONS|MAX_ITERATION)=' \
  /var/ossec/bin/wazuh-control
```

`wazuh-control` の `pstatus()` は、PID ファイルの PID が存在するか（`ps -p` と `kill -0`）だけを確かめ、そのプロセスが本当に Wazuh のデーモンかは確かめていません。Indexer の PID を `wazuh-authd` や `wazuh-db` と取り違えると、それらのデーモンを起動済みと誤って判定するおそれがあります。

また、`checkpid()` は `/var/ossec/bin/.process_list` があるときだけ対象のデーモンを読み込みます。この環境には `.process_list` が無いので、`checkpid()` は事実上何もしません。残った PID ファイルは自動では片付きません。

## 3.3　もう一度確かめる

> **実行先：VM 220**

```bash
echo "===== STALE PID REVALIDATION ====="

for f in \
  /var/ossec/var/run/wazuh-apid_auth-1588.pid \
  /var/ossec/var/run/wazuh-apid_auth-1589.pid \
  /var/ossec/var/run/wazuh-apid_events-1595.pid \
  /var/ossec/var/run/wazuh-apid_exec-1592.pid \
  /var/ossec/var/run/wazuh-authd-1633.pid \
  /var/ossec/var/run/wazuh-db-1649.pid \
  /var/ossec/var/run/wazuh-db-1665.pid
do
  [ -f "$f" ] || continue

  pid=$(cat "$f" 2>/dev/null)

  if ! [[ "$pid" =~ ^[0-9]+$ ]]; then
    echo "$(basename "$f"): EMPTY_OR_INVALID"
  elif [ -d "/proc/$pid" ]; then
    echo "$(basename "$f"): PID_EXISTS"
    ps -p "$pid" -o pid=,ppid=,stat=,comm=
  else
    echo "$(basename "$f"): PROCESS_ABSENT"
  fi
done

echo "===== REVALIDATION COMPLETE ====="
```

| ファイル | 確認の結果 | 対応 |
|---|---|---|
| `wazuh-apid_auth-1588.pid` | プロセス無し | 消す |
| `wazuh-apid_auth-1589.pid` | プロセス無し | 消す |
| `wazuh-apid_events-1595.pid` | プロセス無し | 消す |
| `wazuh-apid_exec-1592.pid` | プロセス無し | 消す |
| `wazuh-authd-1633.pid` | Indexer の Java と PID が重なる | PID ファイルだけ消す |
| `wazuh-db-1649.pid` | Indexer の Java と PID が重なる | PID ファイルだけ消す |
| `wazuh-db-1665.pid` | 空のファイル | 消す |

## 3.4　7つの PID ファイルを消す

PID ファイルだけを消し、プロセスには `kill` を送りません。Indexer の Java のプロセスも止めません。サービスの操作もしません。

> **実行先：VM 220**

```bash
set -eu

DIR=/var/ossec/var/run

FILES="
wazuh-apid_auth-1588.pid
wazuh-apid_auth-1589.pid
wazuh-apid_events-1595.pid
wazuh-apid_exec-1592.pid
wazuh-authd-1633.pid
wazuh-db-1649.pid
wazuh-db-1665.pid
"

echo "===== 1. PRE-DELETE VALIDATION ====="
for name in $FILES; do
    f="$DIR/$name"
    if [ ! -f "$f" ]; then
        echo "ABORT: expected file missing: $name"
        exit 1
    fi
done

echo "ALL_7_TARGETS_PRESENT"

echo
echo "===== 2. DELETE APPROVED PID FILES ONLY ====="
for name in $FILES; do
    rm -- "$DIR/$name"
    echo "DELETED: $name"
done

echo
echo "===== 3. VERIFY DELETION ====="
for name in $FILES; do
    if [ -e "$DIR/$name" ]; then
        echo "ERROR: STILL_EXISTS: $name"
        exit 1
    else
        echo "ABSENT: $name"
    fi
done

echo
echo "===== 4. VERIFY INDEXER PROCESS STILL EXISTS ====="
for pid in 1633 1649; do
    if [ -d "/proc/$pid" ]; then
        ps -p "$pid" -o pid=,stat=,comm=
    else
        echo "WARNING: PID $pid no longer exists"
    fi
done

echo
echo "===== CLEANUP COMPLETE ====="
```

7つのファイルが消え、Indexer のプロセスは残っていることを確かめました。

# 第4章　Wazuh Manager を起動し直す

## 4.1　API を単体で試しに動かす

Manager 全体は起動せず、API だけを手前（フォアグラウンド）で最大30秒動かし、終わる直前のエラーを直接見ます。この試験では、RBAC のデータベースの確認（必要なら権限の調整や移行）が行われ、ポート `55000` を一時的に待ち受け、API の子プロセスと PID ファイルが一時的に作られます。

> **実行先：VM 220**

```bash
echo "===== 1. PRECHECK: API PROCESS ====="
if pgrep -x wazuh-apid >/dev/null 2>&1; then
    echo "ABORT: wazuh-apid process already exists"
    pgrep -a -x wazuh-apid
    exit 0
fi

echo
echo "===== 2. PRECHECK: API PORT 55000 ====="
if ss -lntp 2>/dev/null | grep -q ':55000[[:space:]]'; then
    echo "ABORT: port 55000 is already occupied"
    ss -lntp 2>/dev/null | grep ':55000[[:space:]]'
    exit 0
fi

echo "PRECHECK=PASS"

echo
echo "===== 3. FOREGROUND API DIAGNOSTIC (MAX 30 SECONDS) ====="
timeout --signal=TERM --kill-after=5s 30s \
    /var/ossec/bin/wazuh-apid -f 2>&1
RC=$?
echo "API_DIAGNOSTIC_EXIT=$RC"

echo
echo "===== 4. POSTCHECK: API PROCESS ====="
pgrep -a -x wazuh-apid || echo "NO wazuh-apid PROCESS"

echo
echo "===== 5. POSTCHECK: API PORT ====="
ss -lntp 2>/dev/null | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 6. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s modified=%TY-%Tm-%TdT%TH:%TM:%TS\n' \
  2>/dev/null

echo
echo "===== DIAGNOSTIC COMPLETE ====="
```

**Wazuh API は単体では正しく起動しました。** RBAC のデータベースの確認と API の初期化に成功し、`0.0.0.0:55000` と `[::]:55000` で待ち受け、認証なしの `/` への要求には `401`（想定どおり）を返しました。30秒の制限のあと `Shutdown wazuh-apid server.` が出ています。

> **実行先：VM 220**

```bash
echo "===== 1. DIAGNOSTIC PROCESS STATUS ====="
ps -p 221957,221959,221960,221963,221966 \
  -o pid,ppid,user,stat,comm 2>/dev/null || true

echo
echo "===== 2. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 3. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s\n' |
sort

echo
echo "===== 4. WAZUH MANAGER STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== CHECK COMPLETE ====="
```

試験で起動した API のメインのプロセス・ワーカーのプロセスは残っておらず、ポート `55000` も待ち受けていないことを確かめました。Manager は `failed` のままです。

## 4.2　Manager を1回だけ起動する

設定の変更や、PID ファイルの手で消すことはしません。`ai-defense-manager.service` には触れません。

> **実行先：VM 220**

```bash
echo "===== 1. START WAZUH MANAGER (ONE TIME) ====="
START_TIME=$(date --iso-8601=seconds)
systemctl start wazuh-manager
START_RC=$?
echo "SYSTEMCTL_START_EXIT=$START_RC"

echo
echo "===== 2. MANAGER SERVICE STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== 3. API PROCESS STATUS ====="
pgrep -a -f 'wazuh-apid|wazuh_apid' || echo "NO API PROCESS FOUND"

echo
echo "===== 4. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 5. STARTUP JOURNAL ====="
journalctl -u wazuh-manager \
  --since "$START_TIME" \
  --no-pager -o short-iso |
tail -100

echo
echo "===== 6. START RESULT ====="
echo "SYSTEMCTL_START_EXIT=$START_RC"
echo "===== CHECK COMPLETE ====="
```

`systemctl start wazuh-manager` は正常に終わり、Manager は `active (running)` になりました。API は正しくデーモンになり、`55000` 番ポートで待ち受けています。起動のログには、API が起動の前に、4.1 の試験で残ったワーカーの PID ファイルを「プロセスが無い」と判定して片付け、そのあと `Started wazuh-apid...`、最後に `Completed.` と出ていました。

> **注意：** 11月24日の2回の起動の失敗（06:59 と 21:01 UTC）で、PID 1587 などのプロセスを誰が強制終了したのかは、最後まで特定できませんでした（不足情報メモ）。今回の対処は、残った PID ファイルを片付けてから起動し直したものです。

## 4.3　アラートが作られているか

> **実行先：VM 220**

```bash
echo "===== 1. WAZUH DAEMON STATUS ====="
/var/ossec/bin/wazuh-control status

echo
echo "===== 2. REGISTERED AGENT STATUS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== 3. ALERT FILE METADATA ====="
stat -c '%n SIZE=%s MODIFIED=%y OWNER=%U:%G MODE=%a' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log

echo
echo "===== 4. RECENT ALERT SUMMARY (NO RAW EVENT CONTENT) ====="
if [ -s /var/ossec/logs/alerts/alerts.json ]; then
  tail -100 /var/ossec/logs/alerts/alerts.json |
  jq -s '{
    parsed_events: length,
    latest_timestamp: (map(.timestamp // empty) | last // null),
    severity_counts: (group_by(.rule.level // "unknown") |
      map({level: (.[0].rule.level // "unknown"), count: length})),
    agent_names_present: (map(select(.agent.name? != null)) | length),
    source_ip_present: (map(select(.data.srcip? != null)) | length),
    destination_ip_present: (map(select(.data.dstip? != null)) | length)
  }'
else
  echo "ALERT_FILE_EMPTY_OR_MISSING"
fi

echo
echo "===== CHECK COMPLETE ====="
```

| 確認した項目 | 結果 |
|---|---|
| 主なデーモン（`analysisd`・`remoted`・`logcollector`・`modulesd`・`db`・`authd`・`apid` など） | 動いている |
| 登録したエージェント（`pve`・`lxc-prometheus`・`lxc-grafana`・`postgresql`） | 4台とも `Active` |
| `alerts.json` | 起動のあとに更新された（直近100件を確認） |
| 直近100件の `agent.name` | 100件に有り |
| 直近100件の `data.srcip`・`data.dstip` | 0件（このアラートの群に IP が含まれていない） |

`wazuh-clusterd`・`wazuh-maild` などが止まっているのは、この構成では使わないデーモンなので異常ではありません。

## 4.4　VM 230 まで届くか

VM 230 で、`ai-defense` ユーザーとして既存の取得の関数を呼びます。Relay への GET だけで、本文・IP アドレス・認証情報は表示しません。

> **実行先：VM 230**

```bash
echo "===== WAZUH RELAY EVENT RETRIEVAL TEST ====="

sudo -u ai-defense env PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import asyncio
from collections import Counter

from app.services.wazuh_relay import fetch_wazuh_events

async def main():
    try:
        events = await fetch_wazuh_events(limit=100, since_minutes=60)
    except Exception as exc:
        print("RELAY_FETCH=FAILED")
        print("ERROR_TYPE=" + type(exc).__name__)
        return

    print("RELAY_FETCH=SUCCESS")
    print("EVENT_COUNT=" + str(len(events)))
    print("AGENT_NAME_PRESENT=" + str(sum(bool(e.agent_name) for e in events)))
    print("SOURCE_IP_PRESENT=" + str(sum(bool(e.source_ip) for e in events)))
    print("DESTINATION_IP_PRESENT=" + str(sum(bool(e.destination_ip) for e in events)))
    print("SEVERITY_COUNTS=" + str(dict(Counter(e.severity for e in events))))
    timestamps = [e.observed_at.isoformat() for e in events if e.observed_at]
    print("OLDEST_EVENT=" + (min(timestamps) if timestamps else "NONE"))
    print("LATEST_EVENT=" + (max(timestamps) if timestamps else "NONE"))

asyncio.run(main())
PY

echo
echo "===== RETRIEVAL TEST COMPLETE ====="
```

**VM 230 から Relay を通して100件のイベントを取得でき、100件すべてに `agent_name` が入っていました。** Wazuh Manager → Indexer → Relay → AI Defense Manager の流れが元に戻りました。

# おわりに

第74部で、止まっていた Wazuh Manager を起動し直し、イベントが VM 230 まで届くことを確かめました。

| 項目 | 結果 |
|---|---|
| イベントが0件の原因 | Wazuh Manager が11月24日から `failed`（API の起動の失敗）で、アラートが作られていなかった |
| 見つけたもの | プロセスが無いのに残った PID ファイルと、Indexer に再利用された PID を指す PID ファイル（7つ） |
| 対処 | 7つの PID ファイルだけを消し、API を単体で試してから Manager を1回起動 |
| 結果 | Manager は `active (running)`、エージェント4台は `Active`、VM 230 で100件を取得 |
| 残ったこと | 過去の起動の失敗で、プロセスを強制終了したものは特定できていない |

次の第75部では、Wazuh の API の境目のテストを足し、実際のイベントを AI の分析に通します。
