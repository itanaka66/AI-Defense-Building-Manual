---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第32部　実際の切り替えの確認と欠けたイベントの復旧"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第32部です。第31部で、日付ごとのディレクトリに Default ACL を足し、ログが切り替わっても Collector が新しいファイルを読めるようにしました。ここでは次のことを行います。

1. 11月22日の実際の切り替えのあと、新しいファイルに ACL が引き継がれ、Collector が読み続けていることを確かめる
2. 圧縮済みのアーカイブ（`.json.gz`）と PostgreSQL の件数を日ごとに照らし合わせ、保存されなかったイベントを探す
3. 見つかった 1,898 件を、Collector と同じ検査・同じ INSERT 文で、ロールバックする試し（ドライラン）をしてから復旧する

欠けていた原因は、11月18日 11:00:48 に Collector を初めて起動したとき、`alerts.json` の**最後から**読み始めたことでした（初回の起動は最後から読む作りです）。それより前の 17日分 520 件と 18日分 1,378 件が、PostgreSQL に入っていませんでした。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151）
- 時刻は、とくに断りがなければ UTC です（日本時間はその9時間後）。

# 第1章　実際の切り替えを確かめる

## 1.1　新しいファイル

日本時間 09:05 以降に、第31部の最後のコマンドを実行します。

> **実行先：VM 220**

```bash
echo "===== DAILY JSON FILES ====="
find /var/ossec/logs/alerts/2026/Nov -maxdepth 1 -type f -name 'ossec-alerts-*.json*' -printf '%TY-%Tm-%Td %TH:%TM:%TS | inode=%i | size=%s | %f\n' | sort
echo "===== CURRENT ALERT FILE ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
```

- `ossec-alerts-21.json.gz` が 00:00:11 に作られていた
- 新しい `ossec-alerts-22.json`（inode 5409424）ができ、`alerts.json` も同じ inode を指していた
- 新しいファイルのモードは `640`

## 1.2　ACL と読み取り

```bash
echo "===== NEW FILE ACL ====="
getfacl -p /var/ossec/logs/alerts/2026/Nov/ossec-alerts-22.json
echo "===== COLLECTOR READ TEST ====="
runuser -u wazuh-collector -- test -r /var/ossec/logs/alerts/2026/Nov/ossec-alerts-22.json
echo "COLLECTOR_READ_TEST_EXIT=$?"
echo "===== CURRENT ALERT LINK ====="
stat -c '%n | inode=%i | size=%s | mode=%a' /var/ossec/logs/alerts/alerts.json
```

新しいファイルに `user:wazuh-collector:r-x`（実際の権限は `r--`）が引き継がれ、`COLLECTOR_READ_TEST_EXIT=0` でした。

## 1.3　Collector の読み取り位置

状態ファイルのうち、inode と位置だけを表示します。

```bash
echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState

echo "===== COLLECTOR STATE ====="
python3 -c 'import json; p="/var/lib/wazuh-collector/state.json"; s=json.load(open(p)); print("STATE_INODE:",s.get("inode")); print("STATE_OFFSET:",s.get("offset"))'

echo "===== CURRENT FILE ====="
stat -c 'CURRENT_INODE=%i CURRENT_SIZE=%s' /var/ossec/logs/alerts/alerts.json
```

```text
NRestarts=0
ActiveState=active
SubState=running
===== COLLECTOR STATE =====
STATE_INODE: 5409424
STATE_OFFSET: 335703
===== CURRENT FILE =====
CURRENT_INODE=5409424 CURRENT_SIZE=335703
```

Collector は再起動せずに新しい inode へ切り替わり、ファイルの最後まで読んでいました。

## 1.4　PostgreSQL への保存

> **実行先：postgresql**（OS のユーザー `postgres`）

```bash
psql -d security_workbench -c "
SELECT
    COUNT(*) AS events_after_rotation,
    COUNT(DISTINCT event_id) AS distinct_event_ids,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS latest_ingested_at
FROM incident.alert_events
WHERE ingested_at >= TIMESTAMPTZ '2026-11-22 00:08:18+00';
"
```

新しいファイルができてから 88 件（異なる `event_id` も 88 件）が保存されていました。**11月22日の切り替えは、正しく処理されました。**

# 第2章　切り替えのときの途中の行

## 2.1　途中の行の扱い

> **実行先：VM 220**

```bash
echo "===== ROTATION AND INCOMPLETE-LINE HANDLING ====="
grep -n -A100 -B25 -E 'def read_alert_line|Incomplete alert line discarded at rotation|read_alert_line\(' /usr/local/lib/wazuh-collector/collector.py
```

行の途中（改行が来ていない状態）でファイルが切り替わると、Collector はその行を捨てて警告を出し、新しいファイルの先頭へ移ります。ただし、Wazuh が1行をまとめて書き込んでいれば、ふつうはこの処理には入りません。

```bash
echo "===== COLLECTOR READ SETTINGS ====="
grep -n -E '^(MAX_ALERT_LINE_BYTES|READ_CHUNK_BYTES|POLL_INTERVAL|ALERT_FILE|STATE_FILE)[[:space:]]*=' /usr/local/lib/wazuh-collector/collector.py
echo "===== WRITE / ROTATION SETTINGS ====="
grep -n -E 'analysisd\.min_rotate_interval|monitord\.(day_wait|size_rotate|rotate_log|compress|keep_log_days)' /var/ossec/etc/internal_options.conf
```

Collector は1秒ごとに読み、1行は最大 1MiB です。Wazuh は切り替えの前に10秒待ちます（`day_wait=10`）。

## 2.2　アーカイブに途中の行があるか

圧縮済みのアーカイブの全行を、JSON として読めるか・最後に改行があるかで調べます。

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")

for path in sorted(base.glob("ossec-alerts-*.json.gz")):
    lines = 0
    invalid = 0
    unterminated = False

    with gzip.open(path, "rb") as f:
        for line in f:
            lines += 1
            if not line.endswith(b"\n"):
                unterminated = True
            try:
                json.loads(line)
            except (json.JSONDecodeError, UnicodeDecodeError):
                invalid += 1

    print(
        f"{path.name}: lines={lines}, "
        f"invalid_json={invalid}, "
        f"unterminated_last_line={unterminated}"
    )
PY
```

5ファイル・47,137 行のすべてが JSON として読め、改行のない最後の行もありませんでした。アーカイブに途中の行は残っていません。

# 第3章　保存されなかったイベントを探す

## 3.1　アーカイブの日時の範囲

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path

base = Path("/var/ossec/logs/alerts/2026/Nov")

for path in sorted(base.glob("ossec-alerts-*.json.gz")):
    count = 0
    first = None
    last = None
    missing_timestamp = 0

    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            try:
                obj = json.loads(line)
            except json.JSONDecodeError:
                continue

            ts = obj.get("timestamp")
            if not isinstance(ts, str):
                missing_timestamp += 1
                continue

            count += 1
            if first is None:
                first = ts
            last = ts

    print(
        f"{path.name}: events={count}, "
        f"first={first}, last={last}, "
        f"missing_timestamp={missing_timestamp}"
    )
PY
```

| ファイル | 件数 | 最初 | 最後 |
|---|---:|---|---|
| `ossec-alerts-17.json.gz` | 520 | 11-17 20:14:42 | 11-17 23:54:53 |
| `ossec-alerts-18.json.gz` | 2,144 | 11-18 00:00:31 | 11-18 23:53:10 |
| `ossec-alerts-21.json.gz` | 25,141 | 11-21 00:09:26 | 11-22 00:00:00 |

（19日・20日分も同じように表示されます。）

## 3.2　PostgreSQL の日ごとの件数

> **実行先：postgresql**（`psql` で入り、データベース `security_workbench` に切り替えます）

```sql
\c security_workbench
```

> **注意**：`psql` を引数なしで起動すると、データベース `postgres` につながります。そのままでは `incident.alert_events` が見つかりません。

```sql
SELECT
    (event_timestamp AT TIME ZONE 'UTC')::date AS utc_date,
    COUNT(*) AS db_events,
    COUNT(DISTINCT event_id) AS distinct_event_ids,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-17 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-23 00:00:00+00'
GROUP BY 1
ORDER BY 1;
```

19日・20日・21日は、アーカイブとほぼ同じ件数でした。ところが、**18日はアーカイブの 2,144 件に対して PostgreSQL は 766 件**で、最初のイベントは 11:00:59 でした。17日分は1件もありませんでした。

```sql
SELECT
    COUNT(*) AS db_events_before_1100_utc,
    MIN(event_timestamp) AS first_event,
    MAX(event_timestamp) AS last_event,
    MIN(ingested_at) AS first_ingested_at,
    MAX(ingested_at) AS last_ingested_at
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-18 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-18 11:00:00+00';
```

18日 11:00 より前のイベントは、PostgreSQL に 0 件でした。

## 3.3　原因

> **実行先：VM 220**

```bash
journalctl -u wazuh-collector.service \
  --since "2026-11-18 00:00:00 UTC" \
  --until "2026-11-18 12:00:00 UTC" \
  --no-pager -o short-iso |
grep -Ei 'starting|established|failed|error|warning|rotation|resume|stopped|exit|restart|permission|alert'
```

```text
2026-11-18 11:00:48,467 INFO Initial start at current end of alerts.json
2026-11-18 11:00:48,491 INFO PostgreSQL connection established
```

Collector は 11月18日 11:00:48 に初めて起動し、`alerts.json` の**最後から**読み始めていました。それより前のイベントは読まれていません。ACL や切り替えの問題とは別の、初回の起動の作りによるものです。18日分を、起動の前と後に分けて数えます。

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path
from datetime import datetime, timezone

path = Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz")
cutoff = datetime(2026, 11, 18, 11, 0, 48, tzinfo=timezone.utc)

before = 0
after = 0
invalid = 0

with gzip.open(path, "rt", encoding="utf-8") as f:
    for line in f:
        try:
            obj = json.loads(line)
            ts = datetime.fromisoformat(obj["timestamp"].replace("Z", "+00:00"))
            if ts < cutoff:
                before += 1
            else:
                after += 1
        except (ValueError, KeyError, TypeError, json.JSONDecodeError):
            invalid += 1

print("BEFORE_COLLECTOR_START:", before)
print("AT_OR_AFTER_COLLECTOR_START:", after)
print("INVALID_RECORDS:", invalid)
print("ARCHIVE_TOTAL:", before + after + invalid)
PY
```

```text
BEFORE_COLLECTOR_START: 1378
AT_OR_AFTER_COLLECTOR_START: 766
INVALID_RECORDS: 0
ARCHIVE_TOTAL: 2144
```

起動の後の 766 件は PostgreSQL の件数と一致しました。17日分の 520 件もすべて起動の前のものです。保存されていないのは、**17日の 520 件と 18日の 1,378 件、あわせて 1,898 件**と見込まれます。

# 第4章　復旧の準備

## 4.1　Collector の検査と INSERT 文を使えるか

復旧には、Collector と同じ検査（項目のホワイトリストと入力の検査）と、同じ INSERT 文を使います。

```bash
echo "===== EVENT EXTRACTION AND VALIDATION ====="
grep -n -A105 -B10 '^def extract_event' /usr/local/lib/wazuh-collector/collector.py
echo "===== INSERT AND DUPLICATE HANDLING ====="
grep -n -A28 -B5 '^INSERT_SQL\|^def process_line' /usr/local/lib/wazuh-collector/collector.py
```

- `extract_event()` が、項目のホワイトリストと入力の検査をする
- `INSERT_SQL` は Collector がふだん使うものと同じ
- `event_id` が主キーなので、すでにあるイベントは重複（SQLSTATE `23505`）としてわかる
- Collector のロール（`wazuh_collector`）は INSERT だけでよく、SELECT・UPDATE・DELETE の権限は要らない

## 4.2　アーカイブの中の ID

```bash
python3 - <<'PY'
import gzip
import json
from pathlib import Path
from collections import Counter

base = Path("/var/ossec/logs/alerts/2026/Nov")
files = [
    base / "ossec-alerts-17.json.gz",
    base / "ossec-alerts-18.json.gz",
]

ids = Counter()
invalid = 0
total = 0

for path in files:
    file_count = 0
    with gzip.open(path, "rt", encoding="utf-8") as f:
        for line in f:
            total += 1
            file_count += 1
            try:
                obj = json.loads(line)
                event_id = obj.get("id")
                if isinstance(event_id, str) and event_id:
                    ids[event_id] += 1
                else:
                    invalid += 1
            except (json.JSONDecodeError, UnicodeDecodeError):
                invalid += 1

    print(f"{path.name}: records={file_count}")

duplicates = sum(count - 1 for count in ids.values() if count > 1)

print("TOTAL_RECORDS:", total)
print("VALID_EVENT_IDS:", sum(ids.values()))
print("UNIQUE_EVENT_IDS:", len(ids))
print("DUPLICATE_ID_OCCURRENCES:", duplicates)
print("INVALID_OR_MISSING_IDS:", invalid)
PY
```

2ファイルで 2,664 件、ID はすべて有効で重複もありませんでした。

## 4.3　ロールバックする試し（ドライラン）

本物の PostgreSQL に INSERT してみますが、外側のトランザクションを**必ずロールバック**します。Collector の接続の設定（`DB_CONFIG`）と関数を、`collector.py` から読み込んで使います。接続の設定やパスワードは表示しません。

```bash
python3 - <<'PY'
import gzip
import json
import importlib.util
from pathlib import Path
import psycopg

spec = importlib.util.spec_from_file_location(
    "wazuh_collector",
    "/usr/local/lib/wazuh-collector/collector.py"
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

files = [
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz"),
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz"),
]

class DryRunComplete(Exception):
    pass

connection = psycopg.connect(**collector.DB_CONFIG)
inserted = 0
duplicates = 0
rejected = 0
records = 0

try:
    try:
        with connection.transaction():
            for path in files:
                with gzip.open(path, "rt", encoding="utf-8") as source:
                    for line in source:
                        records += 1
                        try:
                            alert = json.loads(line)
                        except (json.JSONDecodeError, UnicodeDecodeError):
                            rejected += 1
                            continue

                        event = collector.extract_event(alert)
                        if event is None:
                            rejected += 1
                            continue

                        try:
                            with connection.transaction():
                                connection.execute(
                                    collector.INSERT_SQL,
                                    event
                                )
                            inserted += 1
                        except psycopg.errors.UniqueViolation as error:
                            if error.sqlstate != "23505":
                                raise
                            duplicates += 1

            raise DryRunComplete()
    except DryRunComplete:
        pass

    print("DB_ROLE:", connection.info.user)
    print("ARCHIVE_RECORDS:", records)
    print("WOULD_INSERT:", inserted)
    print("ALREADY_EXISTS:", duplicates)
    print("REJECTED:", rejected)
    print("TRANSACTION: ROLLED BACK")
finally:
    connection.close()
PY
```

```text
DB_ROLE: wazuh_collector
ARCHIVE_RECORDS: 2664
WOULD_INSERT: 1898
ALREADY_EXISTS: 766
REJECTED: 0
TRANSACTION: ROLLED BACK
```

新しく入るのは 1,898 件、すでにあるのは 766 件で、見込みどおりでした。ロールバックしたので、PostgreSQL は変わっていません。

# 第5章　1,898 件を復旧する

PostgreSQL に書き込むため、実行する前に承認を取りました。次の条件で行います。

- ふだんの Collector は止めない
- 対象は `ossec-alerts-17.json.gz` と `ossec-alerts-18.json.gz` だけ
- ロールは `wazuh_collector` でなければ中止する
- 全体を1つのトランザクションにし、件数がドライランと違えばすべてロールバックする

> **実行先：VM 220**

```bash
python3 - <<'PY'
import gzip
import json
import importlib.util
from pathlib import Path
import psycopg

spec = importlib.util.spec_from_file_location(
    "wazuh_collector",
    "/usr/local/lib/wazuh-collector/collector.py"
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

files = [
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz"),
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz"),
]

expected = {
    "records": 2664,
    "inserted": 1898,
    "duplicates": 766,
    "rejected": 0,
}

connection = psycopg.connect(**collector.DB_CONFIG)
counts = {
    "records": 0,
    "inserted": 0,
    "duplicates": 0,
    "rejected": 0,
}
seen_ids = set()

try:
    if connection.info.user != "wazuh_collector":
        raise RuntimeError("Unexpected database role; refusing recovery")

    with connection.transaction():
        for path in files:
            if not path.is_file():
                raise FileNotFoundError(path)

            with gzip.open(path, "rt", encoding="utf-8") as source:
                for line in source:
                    counts["records"] += 1
                    alert = json.loads(line)
                    event = collector.extract_event(alert)

                    if event is None:
                        counts["rejected"] += 1
                        continue

                    event_id = event["event_id"]
                    if event_id in seen_ids:
                        raise RuntimeError("Duplicate archive event ID")
                    seen_ids.add(event_id)

                    try:
                        with connection.transaction():
                            connection.execute(
                                collector.INSERT_SQL,
                                event
                            )
                        counts["inserted"] += 1
                    except psycopg.errors.UniqueViolation as error:
                        if error.sqlstate != "23505":
                            raise
                        counts["duplicates"] += 1

        if counts != expected:
            raise RuntimeError(
                f"Count mismatch; transaction will roll back: {counts}"
            )

    print("RECOVERY_STATUS: COMMITTED")
    print("DB_ROLE:", connection.info.user)
    for key, value in counts.items():
        print(f"{key.upper()}:", value)

except Exception as error:
    print("RECOVERY_STATUS: FAILED; TRANSACTION ROLLED BACK")
    print("ERROR_TYPE:", type(error).__name__)
    print("COUNTS_AT_FAILURE:", counts)

finally:
    connection.close()
PY
```

```text
RECOVERY_STATUS: COMMITTED
DB_ROLE: wazuh_collector
RECORDS: 2664
INSERTED: 1898
DUPLICATES: 766
REJECTED: 0
```

# 第6章　復旧のあとの確認

## 6.1　PostgreSQL の件数

`wazuh_collector` は INSERT しかできないため、確かめるのは PostgreSQL のサーバーで行います。

> **実行先：postgresql**（root）

```bash
sudo -u postgres psql -d security_workbench -c "
SELECT
    (event_timestamp AT TIME ZONE 'UTC')::date AS event_date,
    COUNT(*) AS total_records,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_ids,
    MIN(event_timestamp AT TIME ZONE 'UTC') AS first_event_utc,
    MAX(event_timestamp AT TIME ZONE 'UTC') AS last_event_utc
FROM incident.alert_events
WHERE event_timestamp >= TIMESTAMPTZ '2026-11-17 00:00:00+00'
  AND event_timestamp <  TIMESTAMPTZ '2026-11-19 00:00:00+00'
GROUP BY (event_timestamp AT TIME ZONE 'UTC')::date
ORDER BY event_date;
"
```

| 日付 | 件数 | 異なる ID | 重複 |
|---|---:|---:|---:|
| 2026-11-17 | 520 | 520 | 0 |
| 2026-11-18 | 2,144 | 2,144 | 0 |

アーカイブの 2,664 件すべてが保存され、重複もありません。

## 6.2　ふだんの Collector

> **実行先：VM 220**

1.3 と同じコマンドで、サービスと読み取り位置を確かめます。

```bash
echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service -p MainPID -p NRestarts -p ActiveState -p SubState

echo "===== COLLECTOR STATE ====="
python3 -c 'import json; p="/var/lib/wazuh-collector/state.json"; s=json.load(open(p)); print("STATE_INODE:",s.get("inode")); print("STATE_OFFSET:",s.get("offset"))'

echo "===== CURRENT FILE ====="
stat -c 'CURRENT_INODE=%i CURRENT_SIZE=%s' /var/ossec/logs/alerts/alerts.json
```

サービスは `running` で、inode は 5409424、位置とファイルの大きさはどちらも 4,627,640 バイトで一致し、読み残しはありませんでした。Collector のログには、11月22日 00:00:00 に `Switched to new alerts.json inode` が記録されていました。

> **実行先：postgresql**（root）

```bash
sudo -u postgres psql -d security_workbench -c "
SELECT
    COUNT(*) AS records_last_30_minutes,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    MAX(ingested_at) AS latest_ingested_at,
    MAX(event_timestamp) AS latest_event_timestamp
FROM incident.alert_events
WHERE ingested_at >= NOW() - INTERVAL '30 minutes';
"
```

直近30分に 5,753 件（異なる ID も 5,753 件）が保存されていました。ふだんの取り込みも続いています。

# おわりに

第32部で、実際の切り替えを確かめ、保存されていなかったイベントを復旧しました。

| 項目 | 結果 |
|---|---|
| 11月22日の切り替え | 新しいファイルに ACL が引き継がれ、Collector は再起動せずに追従。88 件を保存 |
| アーカイブ | 5ファイル・47,137 行、壊れた行・途中の行なし |
| 欠けていた原因 | 初回の起動（11月18日 11:00:48）で、`alerts.json` の最後から読み始めた |
| 復旧 | 17日 520 件・18日 1,378 件、計 1,898 件を、ドライランのあと1つのトランザクションで保存 |
| 復旧のあと | 17日・18日の 2,664 件がすべて保存、重複 0。ふだんの取り込みも続いている |

次の第33部では、Collector の状態を Prometheus で見張れるようにします。
