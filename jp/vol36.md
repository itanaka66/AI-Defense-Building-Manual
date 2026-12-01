---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第36部　PostgreSQLの点検"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第36部です。第35部までで、Wazuh・Collector・Prometheus のルールまでの監視の基盤ができました。ここでは、Collector がイベントを保存している **PostgreSQL**（LXC 109、192.168.0.151、データベース `security_workbench`、テーブル `incident.alert_events`）を、**読み取りだけで**点検します。

| 点検すること | 結果 |
|---|---|
| つながるか | 正常 |
| Collector のロール（`wazuh_collector`）の権限 | INSERT だけ。管理者の権限なし |
| テーブルの形（主キー・インデックス・制約） | 正常 |
| データの中身（重複・形の誤り） | 55,811 件、異常 0 |
| 取り込みの遅れ | 直近30分は平均 0.86 秒 |
| 容量・VACUUM・接続の数 | 正常 |
| WAL・チェックポイント | 正常。WAL のアーカイブは未設定 |
| バックアップ | **PostgreSQL のバックアップが見当たらない** |

最後の項目が、次の第37部で扱う課題になります。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 220**：security-core（root）
  - **postgresql**：LXC 109（192.168.0.151、root）。SQL は `sudo -u postgres psql …` で実行します

# 第1章　接続と Collector の設定

## 1.1　つながるか

> **実行先：VM 220**

```bash
echo "===== POSTGRESQL CONNECTIVITY ====="
pg_isready -h 192.168.0.151 -p 5432 -t 5
echo "PG_ISREADY_EXIT=$?"
```

```text
192.168.0.151:5432 - accepting connections
PG_ISREADY_EXIT=0
```

## 1.2　Collector がつなぐ先

Collector の `DB_CONFIG` から、接続先の項目だけを取り出します。`DB_CONFIG` には環境変数などを参照する値もあるため、ファイルを Python の構文として読み、決まった項目（`host`・`hostaddr`・`port`・`dbname`・`database`・`user`）の値だけを表示します。パスワードなどは表示しません。

```bash
python3 - <<'PY'
import ast
from pathlib import Path

p = Path("/usr/local/lib/wazuh-collector/collector.py")
tree = ast.parse(p.read_text())

safe_keys = {"host", "hostaddr", "port", "dbname", "database", "user"}

for node in tree.body:
    if not isinstance(node, ast.Assign):
        continue
    if not any(isinstance(t, ast.Name) and t.id == "DB_CONFIG" for t in node.targets):
        continue

    if not isinstance(node.value, ast.Dict):
        print("DB_CONFIG is not a literal dictionary")
        break

    print("===== SAFE DB CONFIGURATION =====")
    for key_node, value_node in zip(node.value.keys, node.value.values):
        if not isinstance(key_node, ast.Constant):
            continue
        key = key_node.value
        if key not in safe_keys:
            continue

        if isinstance(value_node, ast.Constant):
            value = value_node.value
        elif isinstance(value_node, ast.Name):
            value = "<dynamic reference: " + value_node.id + ">"
        else:
            value = "<dynamic expression>"

        print(f"{key} = {value}")
    break
else:
    print("DB_CONFIG assignment not found")
PY
```

```text
===== SAFE DB CONFIGURATION =====
host = postgresql.neomedia.mydns.jp
hostaddr = 192.168.0.151
port = 5432
dbname = security_workbench
user = wazuh_collector
```

# 第2章　テーブルと権限

## 2.1　テーブルの形

> **実行先：postgresql**

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c '\d+ incident.alert_events'
```

| 項目 | 結果 |
|---|---|
| 主キー | `event_id`（同じイベントを二重に入れられない） |
| インデックス | 5つ |
| CHECK 制約 | 3つ（`rule_level` は 0〜16、`srcport` は 0〜65535、`mitre` は JSON のオブジェクト） |
| 生のログの列 | なし（`full_log` などは持たず、決まった項目だけを保存する作り） |

## 2.2　Collector のロールの権限

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    current_user AS inspected_by,
    has_schema_privilege('wazuh_collector', 'incident', 'USAGE') AS schema_usage,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'INSERT') AS can_insert,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'SELECT') AS can_select,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'UPDATE') AS can_update,
    has_table_privilege('wazuh_collector', 'incident.alert_events', 'DELETE') AS can_delete;
"
```

```text
 inspected_by | schema_usage | can_insert | can_select | can_update | can_delete
--------------+--------------+------------+------------+------------+------------
 postgres     | t            | t          | f          | f          | f
```

Collector はイベントを書き込めますが、すでにあるデータを読む・変える・消すことはできません。Collector が乗っ取られても、保存済みのイベントを書き換えられにくくする大事な守りです。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    rolname,
    rolsuper AS is_superuser,
    rolinherit AS inherits_roles,
    rolcreaterole AS can_create_roles,
    rolcreatedb AS can_create_databases,
    rolcanlogin AS can_login,
    rolreplication AS can_replicate,
    rolbypassrls AS bypasses_row_security
FROM pg_roles
WHERE rolname = 'wazuh_collector';
"
```

`can_login` だけが `t` で、スーパーユーザー・ロールの継承・ロールや DB を作る権限・複製・RLS を超える権限は、すべて `f` でした。この権限は変えません。

# 第3章　データの中身

## 3.1　形の誤りと重複

個々のイベント（IP アドレスやエージェントの名前など）は表示せず、集計の値だけを見ます。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT event_id) AS unique_event_ids,
    COUNT(*) FILTER (WHERE rule_level < 0 OR rule_level > 16) AS invalid_rule_levels,
    COUNT(*) FILTER (WHERE srcport < 0 OR srcport > 65535) AS invalid_source_ports,
    COUNT(*) FILTER (WHERE jsonb_typeof(mitre) <> 'object') AS invalid_mitre_objects,
    COUNT(*) FILTER (WHERE cardinality(rule_groups) = 0) AS empty_rule_groups,
    COUNT(*) FILTER (WHERE event_timestamp > now() + interval '5 minutes') AS future_events,
    COUNT(*) FILTER (WHERE ingested_at < event_timestamp) AS negative_ingestion_lag,
    ROUND(
        EXTRACT(EPOCH FROM (now() - MAX(ingested_at)))::numeric,
        2
    ) AS latest_ingestion_age_seconds,
    ROUND(
        AVG(EXTRACT(EPOCH FROM (ingested_at - event_timestamp)))::numeric,
        3
    ) AS avg_ingestion_lag_seconds
FROM incident.alert_events;
"
```

| 項目 | 結果 |
|---|---:|
| 件数 | 55,811 |
| 異なる `event_id` | 55,811 |
| ルールのレベル・送信元のポート・MITRE の形の誤り | 0 |
| ルールのグループが空 | 0 |
| 未来の日時・取り込みが先になっている | 0 |
| 最後の取り込みからの時間 | 137.03 秒 |
| 取り込みの遅れの平均 | 19,468.776 秒 |

平均の遅れが約5時間半と大きく出ていますが、第32部で過去のアーカイブをあとから入れた分が平均を押し上げていると考えられます。期間ごとに分けて見ます。

## 3.2　期間ごとの取り込みの遅れ

> **メモ**：PostgreSQL では、同じ SELECT の中で付けた別名（`ingestion_period`）を、`ORDER BY` の中の `CASE` から参照できません（`column "ingestion_period" does not exist` になります）。次のコマンドは、先に CTE（`WITH`）で期間を決めてから集計しています。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
WITH classified AS (
    SELECT
        CASE
            WHEN ingested_at >= now() - interval '30 minutes' THEN 'last_30m'
            WHEN ingested_at >= now() - interval '24 hours' THEN 'last_24h'
            ELSE 'older'
        END AS ingestion_period,
        EXTRACT(EPOCH FROM (ingested_at - event_timestamp)) AS lag_seconds
    FROM incident.alert_events
)
SELECT
    ingestion_period,
    COUNT(*) AS records,
    ROUND(AVG(lag_seconds)::numeric, 2) AS avg_lag_seconds,
    ROUND(percentile_cont(0.50) WITHIN GROUP (ORDER BY lag_seconds)::numeric, 2) AS median_lag_seconds,
    ROUND(percentile_cont(0.95) WITHIN GROUP (ORDER BY lag_seconds)::numeric, 2) AS p95_lag_seconds,
    ROUND(MAX(lag_seconds)::numeric, 2) AS max_lag_seconds
FROM classified
GROUP BY ingestion_period
ORDER BY CASE ingestion_period
    WHEN 'last_30m' THEN 1
    WHEN 'last_24h' THEN 2
    ELSE 3
END;
"
```

| 期間 | 件数 | 平均 | 中央値 | 95% |
|---|---:|---:|---:|---:|
| 直近30分 | 15 | 0.86 秒 | 0.91 秒 | 0.99 秒 |
| 直近24時間（30分を除く） | 35,705 | 18,587.53 秒 | 1.07 秒 | 322,119.38 秒 |
| それより前 | 20,098 | 21,042.09 秒 | 11,725.46 秒 | 61,876.70 秒 |

直近30分は1秒もかからずに取り込まれていて、いまの取り込みは正常です。24時間の中央値も約1秒で、平均が大きいのは、あとから入れた古いイベントがあるためです。

# 第4章　容量と接続

## 4.1　テーブルの大きさと VACUUM

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    schemaname,
    relname AS table_name,
    pg_size_pretty(pg_relation_size(relid)) AS table_size,
    pg_size_pretty(pg_indexes_size(relid)) AS indexes_size,
    pg_size_pretty(pg_total_relation_size(relid)) AS total_size,
    n_live_tup AS estimated_live_rows,
    n_dead_tup AS estimated_dead_rows,
    last_vacuum,
    last_autovacuum,
    last_analyze,
    last_autoanalyze
FROM pg_stat_user_tables
WHERE schemaname = 'incident'
  AND relname = 'alert_events';
"
```

テーブルは 12MB、インデックスは 6008kB、あわせて 18MB でした。生きている行は約 55,826、不要な行は 766（約1.4%）で、自動の VACUUM と ANALYZE も動いていました。手で VACUUM をする必要はありません。

## 4.2　接続の数

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    current_setting('max_connections') AS max_connections,
    COUNT(*) AS total_connections,
    COUNT(*) FILTER (WHERE state = 'active') AS active_connections,
    COUNT(*) FILTER (WHERE state = 'idle') AS idle_connections,
    COUNT(*) FILTER (WHERE state = 'idle in transaction') AS idle_in_transaction,
    COUNT(*) FILTER (WHERE usename = 'wazuh_collector') AS collector_connections
FROM pg_stat_activity;
"
```

上限 100 に対して 14 の接続で、`idle in transaction`（トランザクションを開いたまま止まっている接続）は 0、Collector の接続は 1 でした。

## 4.3　データベースの大きさ

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    datname AS database_name,
    pg_size_pretty(pg_database_size(datname)) AS database_size,
    pg_database_size(datname) AS database_size_bytes
FROM pg_database
WHERE datname = 'security_workbench';
"
```

`security_workbench` 全体で 26MB でした。

# 第5章　WAL とチェックポイント

## 5.1　レプリケーションのスロット

使われていないスロットがあると、WAL が消されずにたまり続けます。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    slot_name,
    slot_type,
    active,
    restart_lsn,
    CASE
        WHEN restart_lsn IS NOT NULL
        THEN pg_size_pretty(
            pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)::bigint
        )
        ELSE NULL
    END AS retained_wal
FROM pg_replication_slots;

SELECT
    COUNT(*) AS replication_slot_count
FROM pg_replication_slots;
"
```

スロットは 0 でした。

## 5.2　WAL とチェックポイントの設定

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'wal_level',
    'wal_keep_size',
    'max_wal_size',
    'min_wal_size',
    'checkpoint_timeout',
    'checkpoint_completion_target',
    'archive_mode',
    'archive_timeout',
    'full_page_writes',
    'synchronous_commit'
)
ORDER BY name;
"
```

| 設定 | 値 |
|---|---|
| `wal_level` | `replica` |
| `max_wal_size` / `min_wal_size` | 1GB / 80MB |
| `checkpoint_timeout` | 300 秒 |
| `checkpoint_completion_target` | 0.9 |
| `full_page_writes` | `on` |
| `synchronous_commit` | `on` |
| `archive_mode` | `off` |
| `wal_keep_size` | 0 |

障害のときの整合性とコミットの確かさに関わる `full_page_writes` と `synchronous_commit` は、どちらも `on` です。一方、`archive_mode` が `off` のため、WAL のアーカイブを使って好きな時点に戻す復旧（PITR）はできません。

## 5.3　チェックポイントの実績

> **メモ**：PostgreSQL 17 の `pg_stat_checkpointer` には `num_done` の列がありません（`column "num_done" does not exist` になります）。先に列の名前を確かめます。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'pg_catalog'
  AND table_name = 'pg_stat_checkpointer'
ORDER BY ordinal_position;
"
```

`num_timed`・`num_requested`・`restartpoints_timed`・`restartpoints_req`・`restartpoints_done`・`write_time`・`sync_time`・`buffers_written`・`stats_reset` がありました。

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    stats_reset,
    num_timed AS scheduled_checkpoints,
    num_requested AS requested_checkpoints,
    restartpoints_timed,
    restartpoints_req,
    restartpoints_done,
    ROUND(write_time::numeric, 2) AS write_time_ms,
    ROUND(sync_time::numeric, 2) AS sync_time_ms,
    buffers_written,
    pg_size_pretty(
        (buffers_written * current_setting('block_size')::bigint)
    ) AS checkpoint_write_volume
FROM pg_stat_checkpointer;
"
```

統計を取り始めた 2026-11-17 から、決まった時刻のチェックポイントが 1,349 回、求められたチェックポイントは 4 回だけでした。書き込みは約 241MB、同期の時間は合計約28秒で、チェックポイントは安定しています。

## 5.4　WAL のファイル

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    pg_size_pretty(COALESCE(SUM(size), 0)::bigint) AS wal_directory_size,
    COUNT(*) AS wal_file_count,
    pg_size_pretty(
        COALESCE(MAX(size), 0)::bigint
    ) AS largest_file
FROM pg_ls_waldir();
"
```

WAL は 32MB（16MB のファイルが2つ）で、上限の 1GB に対して小さく、たまってもいません。

# 第6章　バックアップを探す

## 6.1　アーカイブとデータの場所

```bash
sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'data_directory',
    'archive_mode',
    'archive_command',
    'archive_timeout',
    'wal_level'
)
ORDER BY name;
"
```

データは `/var/lib/postgresql/17/main`（PostgreSQL 17）にあり、`archive_mode` は `off`、`archive_command` は `(disabled)` でした。

## 6.2　バックアップのサービスとファイル

```bash
echo "===== BACKUP RELATED SYSTEMD UNITS ====="
systemctl list-timers --all --no-pager | grep -Ei 'backup|postgres|pgbackrest|barman|borg|restic|rclone|snapshot'
echo "===== BACKUP RELATED SERVICES ====="
systemctl list-units --type=service --all --no-pager | grep -Ei 'backup|postgres|pgbackrest|barman|borg|restic|rclone'
echo "===== COMMON BACKUP DIRECTORIES ====="
for d in /var/backups /backup /backups /srv/backup /mnt/backup; do
    if [ -d "$d" ]; then
        stat -c '%A %U:%G %n' "$d"
    fi
done
```

見つかったのは `dpkg-db-backup.timer`（Debian のパッケージの管理の DB のバックアップで、PostgreSQL のバックアップではありません）と、PostgreSQL 本体のサービスだけでした。pgBackRest・Barman・Borg・Restic などもありません。ファイルの名前・時刻・大きさだけを見ます（中身は読みません）。

```bash
echo "===== /var/backups FILE INVENTORY ====="
find /var/backups -maxdepth 3 -type f \
  -printf '%TY-%Tm-%Td %TH:%TM | %s bytes | %p\n' \
  2>/dev/null | sort -r

echo "===== BACKUP-RELATED CRON FILE NAMES ====="
find /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly \
  -maxdepth 1 -type f \
  \( -iname '*backup*' -o -iname '*postgres*' -o -iname '*pg*' \) \
  -printf '%p\n' 2>/dev/null
```

`/var/backups` にあるのは `alternatives.tar.0` や `dpkg.*` などパッケージの管理のファイルだけで、PostgreSQL のバックアップのファイルも、cron のジョブもありませんでした。

| 項目 | 結果 |
|---|---|
| PostgreSQL のバックアップのファイル | なし |
| PostgreSQL 用の cron | なし |
| PostgreSQL 用の systemd のタイマー | なし |
| WAL のアーカイブ | 無効 |

**調べた範囲では、PostgreSQL のデータを戻すためのバックアップがありません。** データベースが壊れると、Wazuh から集めたイベントや分析の記録を失うおそれがあります。

# おわりに

第36部で、PostgreSQL を読み取りだけで点検しました。

| 項目 | 結果 |
|---|---|
| Collector の権限 | INSERT だけ（SELECT・UPDATE・DELETE なし、管理者の権限なし） |
| データ | 55,811 件、重複・形の誤り 0 |
| 取り込みの遅れ | 直近30分は平均 0.86 秒 |
| 容量 | テーブル 18MB、DB 26MB、不要な行 1.4% |
| 接続 | 100 のうち 14、`idle in transaction` 0 |
| WAL・チェックポイント | 正常（WAL 32MB、スロット 0） |
| 課題 | WAL のアーカイブなし、PostgreSQL のバックアップなし |

次の第37部では、PostgreSQL が動いている LXC 109 を Proxmox でバックアップし、別の番号の LXC に戻して、本当に復元できるかを試します。
