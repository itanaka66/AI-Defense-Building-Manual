---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第44部　復元したデータベースを本番と比べる"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第44部で、第2巻の最後の部です。第43部で、再起動のあとの NFS のマウントと、LXC 109 のバックアップの失敗を直しました。ここでは、バックアップの仕組みが全体として正しく動いているかを確かめ、第41部で復元した CTID 310 のデータベースを、本番の CTID 109 と細かく比べます。

1. Proxmox がバックアップを正式なバックアップとして認識しているか、ジョブと起動の依存関係が残っているかを確かめる
2. 復元の試験の用の CTID 310 と thin pool の状態を確かめる
3. CTID 310 をネットワークを切ったまま起動し、PostgreSQL を確かめる
4. 17個のデータベースの、テーブル・ビュー・インデックス・制約・拡張機能・スキーマの定義を、CTID 109 と比べる

データの変更・設定の変更・サービスの再起動はしません。すべて読み取りだけです。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

# 第1章　バックアップの仕組みを確かめる

## 1.1　カタログ・ジョブ・起動の依存関係

> **実行先：pve**

```bash
echo "===== PVE BACKUP CATALOG ====="
pvesm list truenas-backup --content backup --vmid 109

echo
echo "===== LXC109 SCHEDULED JOB ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

echo
echo "===== NFS MOUNT READINESS DEPENDENCY ====="
systemctl show mnt-pve-backup.mount \
  -p LoadState \
  -p ActiveState \
  -p SubState \
  -p Requires \
  -p After

echo
echo "===== TRUENAS READINESS SERVICE ====="
systemctl show truenas-nfs-ready.service \
  -p LoadState \
  -p ActiveState \
  -p SubState

echo
echo "===== BACKUP ARCHIVE AND LOG ====="
ls -lh \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  /var/log/vzdump/lxc-109.log
```

| 項目 | 結果 |
|---|---|
| バックアップのカタログ | LXC 109 の2世代（11月22日 20:28、11月23日 09:43）が登録されている |
| `lxc109-daily` | 毎日 03:00、snapshot、zstd、`truenas-backup`、日次7・週次4・月次3、`/var/tmp`、有効 |
| `mnt-pve-backup.mount` | `Requires=truenas-nfs-ready.service`・`After=truenas-nfs-ready.service` |
| `truenas-nfs-ready.service` | `inactive/dead`（oneshot のサービスが正常に終わった状態） |

アーカイブは NFS の上にあるだけでなく、Proxmox のバックアップのカタログにも登録されています。

## 1.2　復元の方法と、アーカイブの中の設定

> **実行先：pve**

```bash
echo "===== PCT RESTORE OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONTAINER CONFIG ====="
tar --use-compress-program=unzstd \
  -xOf /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== STORAGE STATUS ====="
pvesm status

echo
echo "===== EXISTING CONTAINER 109 CONFIG ====="
pct config 109
```

アーカイブに記録された設定は、いまの CT109 と同じでした（Debian・amd64、2 vCPU、メモリ 4GB、ルートのディスク 50GB、非特権、`nesting=1,keyctl=1`、`192.168.0.151/24`、`onboot=1`）。本番の CT109 を上書きせず、別の CTID で確かめます。

## 1.3　CTID 310 と thin pool

> **実行先：pve**

```bash
echo "===== PVE THIN POOL STATUS ====="
lvs -a -o vg_name,lv_name,lv_size,lv_attr,pool_lv,data_percent,metadata_percent pve

echo
echo "===== LOCAL-LVM POOL ONLY ====="
lvs -o vg_name,lv_name,lv_size,lv_attr,data_percent,metadata_percent pve/data

echo
echo "===== CT310 DISK VOLUME ====="
lvs -a | grep -E 'vm-310|snap_vm-310|LV'

echo
echo "===== CT109 DISK VOLUME ====="
lvs -a | grep -E 'vm-109|snap_vm-109|LV'

echo
echo "===== CT310 AND CT109 STATUS ====="
pct status 310
pct status 109
```

| 項目 | 状態 |
|---|---|
| `pve/data` | 794.30GiB、データの使用率 61.90%、メタデータ 2.19% |
| VG のまだ割り当てていない領域 | 16GiB |
| CTID 310 | 止まっている。rootfs `local-lvm:vm-310-disk-0`（50GB、使用率 5.47%）、`link_down=1`、`onboot=0` |
| CTID 109 | 動いている |

CTID 310 は第41部で復元したものがそのまま残っていて、ネットワークも切れています。新しい復元先は作らず、これを使います。

# 第2章　CTID 310 を起動して確かめる

## 2.1　ネットワークを切ったまま起動する

> **実行先：pve**

```bash
echo "===== VERIFY CT310 IS STOPPED ====="
pct status 310

echo
echo "===== VERIFY NETWORK IS DISCONNECTED ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== START RESTORE TEST CONTAINER CT310 ====="
pct start 310
START_EXIT=$?
echo "START_EXIT=$START_EXIT"

echo
echo "===== VERIFY CT310 STATUS ====="
pct status 310

echo
echo "===== VERIFY CT109 REMAINS RUNNING ====="
pct status 109

echo
echo "===== VERIFY CT310 NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'
```

CTID 310 は `running`、本番の CTID 109 も `running`、CTID 310 は `link_down=1`・`onboot=0` のままです。

## 2.2　PostgreSQL の状態

> **実行先：pve**

```bash
echo "===== CT310 POSTGRESQL SERVICE STATUS ====="
pct exec 310 -- systemctl status postgresql --no-pager

echo
echo "===== POSTGRESQL CLUSTER LIST ====="
pct exec 310 -- pg_lsclusters

echo
echo "===== POSTGRESQL LOCAL READINESS ====="
pct exec 310 -- pg_isready -h 127.0.0.1

echo
echo "===== POSTGRESQL LISTENING SOCKETS ====="
pct exec 310 -- ss -lntp

echo
echo "===== CT310 NETWORK INTERFACES ====="
pct exec 310 -- ip -brief address

echo
echo "===== CT310 NETWORK ROUTES ====="
pct exec 310 -- ip route
```

PostgreSQL 17 の `main` は `online`、`127.0.0.1:5432` で接続を受け付け、`eth0` は `DOWN`、経路は無しでした。PostgreSQL は `0.0.0.0:5432` と `[::]:5432` でも待ち受けていますが、仮想の NIC が切れているので外には届きません。検証の間はこの隔離を保ちます。

## 2.3　データベースの一覧

> **実行先：pve**

```bash
echo "===== POSTGRESQL VERSION ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "SELECT version();"

echo
echo "===== DATABASE INVENTORY ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT
    datname AS database_name,
    pg_size_pretty(pg_database_size(datname)) AS database_size,
    datallowconn AS connections_allowed
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== USER TABLE COUNTS BY DATABASE ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT
        count(*) FILTER (WHERE table_type = '\''BASE TABLE'\'') AS base_tables,
        count(*) FILTER (WHERE table_type = '\''VIEW'\'') AS views
    FROM information_schema.tables
    WHERE table_schema NOT IN ('\''pg_catalog'\'', '\''information_schema'\'');
    "
done
'

echo
echo "===== DATABASE RECOVERY STATUS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT
    pg_is_in_recovery() AS in_recovery,
    current_setting('data_directory') AS data_directory,
    current_setting('server_version') AS server_version;
"
```

PostgreSQL 17.11、クラスタ `17/main` は `online`、データベースは17個、`pg_is_in_recovery()` は `false` でした。`postgresql.service` が `active (exited)` なのは、Debian の管理用のサービスとしては正常です。

## 2.4　所有者・拡張機能・インデックス・ログ

> **実行先：pve**

```bash
echo "===== DATABASE OWNERS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT datname, pg_get_userbyid(datdba) AS owner
FROM pg_database
WHERE datistemplate = false
ORDER BY datname;
"

echo
echo "===== POSTGRESQL ROLES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin
FROM pg_roles
WHERE rolname !~ '^pg_'
ORDER BY rolname;
"

echo
echo "===== INSTALLED EXTENSIONS BY DATABASE ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT extname, extversion
    FROM pg_extension
    ORDER BY extname;
    "
done
'

echo
echo "===== INVALID INDEX CHECK ====="
pct exec 310 -- bash -c '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "SELECT datname FROM pg_database WHERE datistemplate = false AND datallowconn = true ORDER BY datname"); do
    echo "--- DATABASE: $db ---"
    runuser -u postgres -- psql -X -d "$db" -c "
    SELECT n.nspname AS schema_name, c.relname AS index_name,
           i.indisvalid, i.indisready
    FROM pg_index i
    JOIN pg_class c ON c.oid = i.indexrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE NOT i.indisvalid OR NOT i.indisready;
    "
done
'

echo
echo "===== POSTGRESQL STARTUP LOG ====="
pct exec 310 -- bash -c \
'tail -n 100 /var/log/postgresql/postgresql-17-main.log'
```

各データベースに所有者があり、`vector` は `easywrider`・`postgres`・`vector_db` で `0.8.7`、全部のデータベースで無効なインデックス（`indisvalid=false` または `indisready=false`）は0件でした。

ロールの一覧のコマンドでは、`!~` が Bash の履歴の展開として解釈され、システムのロールを除く条件が効いていませんでした。データの壊れではありません。直したコマンドで取り直し、`pg_amcheck` があるかも確かめます。

> **実行先：pve**

```bash
echo "===== POSTGRESQL ROLES (CORRECTED) ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -c "
SELECT rolname, rolsuper, rolcreaterole, rolcreatedb, rolcanlogin
FROM pg_roles
WHERE left(rolname, 3) <> 'pg_'
ORDER BY rolname;
"

echo
echo "===== PG_AMCHECK AVAILABILITY ====="
pct exec 310 -- bash -c '
if command -v pg_amcheck >/dev/null 2>&1; then
    command -v pg_amcheck
    pg_amcheck --version
else
    echo "pg_amcheck: NOT INSTALLED"
fi
'

echo
echo "===== POSTGRESQL ERROR LOG SUMMARY ====="
pct exec 310 -- bash -c "
grep -Ei 'FATAL|PANIC|ERROR|corrupt|invalid page|checksum' \
  /var/log/postgresql/postgresql-17-main.log | tail -n 80
"

echo
echo "===== CT310 ROOT FILESYSTEM USAGE ====="
pct exec 310 -- df -h /
```

| 項目 | 結果 |
|---|---|
| ロール | 18個を取得できた |
| CTID 310 の rootfs | 空き 45GB |
| `pg_amcheck` | 入っていない（ここでは入れない） |

## 2.5　ログのエラーを切り分ける

ログには、`alert_events_pkey` の重複のキーのエラー（Wazuh の Collector の重複した INSERT の記録）、`security_workbench` の診断の SQL のエラー、起動の途中の接続による `FATAL` がありました。

> **実行先：pve**

```bash
echo "===== CT310 POSTGRESQL LOG TIMELINE ====="
pct exec 310 -- bash -c '
echo "--- First log entries ---"
head -n 25 /var/log/postgresql/postgresql-17-main.log

echo
echo "--- Latest log entries ---"
tail -n 35 /var/log/postgresql/postgresql-17-main.log
'

echo
echo "===== CT310 POSTGRESQL START TIME ====="
pct exec 310 -- systemctl show postgresql@17-main \
  -p ActiveState -p ActiveEnterTimestamp -p ExecMainStartTimestamp

echo
echo "===== CT310 SYSTEM BOOT TIME ====="
pct exec 310 -- uptime -s

echo
echo "===== BACKUP ARCHIVE TIMESTAMP ====="
stat -c 'File=%n%nSize=%s bytes%nModified=%y' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst

echo
echo "===== CT310 CURRENT STATUS ====="
pct status 310
```

時刻を並べると、これらはバックアップの前から本番で記録されていたものや、診断のクエリの失敗、起動の途中の接続によるもので、データベースの壊れを示すものではありませんでした。

# 第3章　本番と比べる

バックアップを取ったあとも CT109 は動いているので、データが完全に同じであることは求めません。構造が同じかを比べます。

## 3.1　データベースの名前と大きさ

> **実行先：pve**

```bash
echo "===== CT109 PRODUCTION STATUS ====="
pct status 109

echo
echo "===== CT310 RESTORE TEST STATUS ====="
pct status 310

echo
echo "===== DATABASE INVENTORY COMPARISON ====="
for CT in 109 310; do
    echo
    echo "===== CT${CT} ====="
    pct exec "$CT" -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
    SELECT
        d.datname AS database_name,
        pg_database_size(d.datname) AS size_bytes,
        pg_size_pretty(pg_database_size(d.datname)) AS size,
        (
            SELECT count(*)
            FROM information_schema.tables t
            WHERE t.table_schema NOT IN ('pg_catalog', 'information_schema')
              AND t.table_type = 'BASE TABLE'
              AND t.table_catalog = d.datname
        ) AS base_tables
    FROM pg_database d
    WHERE d.datistemplate = false
    ORDER BY d.datname;
    "
done

echo
echo "===== RESTORE TEST CONTAINER CONFIGURATION ====="
pct config 310 | grep -E '^(hostname|onboot|net[0-9]+|rootfs|unprivileged):'
```

CT109 と CT310 の両方に17個のデータベースがあり、名前もすべて同じでした。大きさには数KB〜約1MB の差がありますが、バックアップのあとの本番の更新による差と考えられます。CT310 は `onboot: 0`・`link_down=1` のままです。

## 3.2　テーブルとビューの数

`information_schema.tables` は接続しているデータベースしか見ないので、データベースごとに接続して数えます。

> **実行先：pve**

```bash
for CT in 109 310; do
    echo
    echo "===== CT${CT}: PER-DATABASE OBJECT COUNTS ====="

    pct exec "$CT" -- bash -c '
    DB_LIST=$(runuser -u postgres -- psql -X -At -d postgres \
        -c "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname")

    while IFS= read -r DB; do
        [ -n "$DB" ] || continue

        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            current_database(),
            count(*) FILTER (WHERE c.relkind IN (chr(114), chr(112))),
            count(*) FILTER (WHERE c.relkind = chr(118)),
            count(*) FILTER (WHERE c.relkind = chr(109))
        FROM pg_class c
        JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97)
          AND c.relkind IN (chr(114), chr(112), chr(118), chr(109));
        " 2>&1
    done <<< "$DB_LIST"
    '
done
```

出力は `データベース名|テーブル数|ビュー数|マテリアライズドビュー数` です。**17個のデータベースすべてで、CT109 と CT310 の数が同じでした**（テーブル 合計266、ビュー 1、マテリアライズドビュー 0）。

| データベース | テーブル（CT109） | テーブル（CT310） |
|---|---|---|
| agent_db | 18 | 18 |
| agent_memory | 31（ビュー 1） | 31（ビュー 1） |
| aipmo | 23 | 23 |
| easywrider | 29 | 29 |
| movie | 22 | 22 |
| novel | 22 | 22 |
| orchivio | 55 | 55 |
| winfilemgr | 8 | 8 |
| writers | 12 | 12 |

ほかの8個のデータベースも同じです。

## 3.3　インデックス・制約・拡張機能

> **実行先：pve**

```bash
for CT in 109 310; do
    echo
    echo "========================================"
    echo " CT${CT}: INDEX / CONSTRAINT / EXTENSION"
    echo "========================================"

    pct exec "$CT" -- bash -c '
    DB_LIST=$(runuser -u postgres -- psql -X -At -d postgres \
        -c "SELECT datname FROM pg_database WHERE datistemplate = false ORDER BY datname")

    while IFS= read -r DB; do
        [ -n "$DB" ] || continue

        echo
        echo "--- DATABASE: $DB ---"

        echo "[INDEXES]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            count(*),
            count(*) FILTER (WHERE NOT i.indisvalid),
            count(*) FILTER (WHERE NOT i.indisready)
        FROM pg_index i
        JOIN pg_class ic ON ic.oid = i.indexrelid
        JOIN pg_namespace n ON n.oid = ic.relnamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97);
        "

        echo "[CONSTRAINTS: PRIMARY / FOREIGN / UNIQUE / CHECK / EXCLUSION]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT
            count(*) FILTER (WHERE contype = chr(112)),
            count(*) FILTER (WHERE contype = chr(102)),
            count(*) FILTER (WHERE contype = chr(117)),
            count(*) FILTER (WHERE contype = chr(99)),
            count(*) FILTER (WHERE contype = chr(120))
        FROM pg_constraint c
        JOIN pg_namespace n ON n.oid = c.connamespace
        WHERE left(n.nspname, 3) <> chr(112)||chr(103)||chr(95)
          AND n.nspname <> chr(105)||chr(110)||chr(102)||chr(111)||chr(114)||chr(109)||chr(97)||chr(116)||chr(105)||chr(111)||chr(110)||chr(95)||chr(115)||chr(99)||chr(104)||chr(101)||chr(109)||chr(97);
        "

        echo "[EXTENSIONS]"
        runuser -u postgres -- psql -X -At -F "|" -d "$DB" -c "
        SELECT extname, extversion
        FROM pg_extension
        ORDER BY extname;
        "
    done <<< "$DB_LIST"
    '
done
```

インデックスは全部で534個（無効・未準備は0個）、主キー・外部キー・一意制約・CHECK 制約の数、拡張機能の名前とバージョン（`vector 0.8.7` が3つ、`plpgsql 1.0` が17個）が、すべて同じでした。

## 3.4　スキーマの定義

数だけでなく、テーブルの定義・列・データの型・インデックスや制約の定義まで比べます。`pg_dump --schema-only` の出力を SHA256 にします。データの本体は出力しません。

> **実行先：pve**

```bash
for DB in agent_db agent_memory aiagent aipmo cerebrum easywrider movie nfaipmo novel orchivio postgres security_workbench tester vector_db winfilemgr writer writers; do
    echo
    echo "===== DATABASE: $DB ====="

    for CT in 109 310; do
        echo -n "CT${CT}: "

        pct exec "$CT" -- runuser -u postgres -- \
            pg_dump --schema-only --dbname="$DB" 2>/dev/null |
            sed '/^\\restrict /d; /^\\unrestrict /d' |
            sha256sum
    done
done
```

17個のうち16個は、CT109 と CT310 の SHA256 が同じでした。違ったのは `novel` だけです。

## 3.5　`novel` の差

> **実行先：pve**

```bash
echo "===== NOVEL SCHEMA DIFFERENCE CHECK ====="

WORKDIR="$(mktemp -d /var/tmp/novel-schema-diff.XXXXXX)"
echo "WORKDIR=$WORKDIR"

echo
echo "===== EXPORT CT109 ====="
pct exec 109 -- runuser -u postgres -- \
  pg_dump --schema-only --dbname=novel \
  > "$WORKDIR/ct109.raw.sql" \
  2> "$WORKDIR/ct109.stderr"
echo "CT109_PG_DUMP_EXIT=$?"

echo
echo "===== EXPORT CT310 ====="
pct exec 310 -- runuser -u postgres -- \
  pg_dump --schema-only --dbname=novel \
  > "$WORKDIR/ct310.raw.sql" \
  2> "$WORKDIR/ct310.stderr"
echo "CT310_PG_DUMP_EXIT=$?"

echo
echo "===== NORMALIZE DUMP HEADERS ====="
sed '/^\\restrict /d; /^\\unrestrict /d' \
  "$WORKDIR/ct109.raw.sql" > "$WORKDIR/ct109.sql"
sed '/^\\restrict /d; /^\\unrestrict /d' \
  "$WORKDIR/ct310.raw.sql" > "$WORKDIR/ct310.sql"

echo
echo "===== DUMP SIZES ====="
wc -c "$WORKDIR/ct109.sql" "$WORKDIR/ct310.sql"

echo
echo "===== STDERR ====="
cat "$WORKDIR/ct109.stderr"
cat "$WORKDIR/ct310.stderr"

echo
echo "===== SCHEMA DIFF ====="
diff -u "$WORKDIR/ct109.sql" "$WORKDIR/ct310.sql" | head -240
echo "DIFF_EXIT=${PIPESTATUS[0]}"

echo
echo "===== TEMPORARY FILES ====="
echo "$WORKDIR"
```

CT109 にあって CT310 に無い列が2つありました（`ollama_api_key`・`controller_ollama_api_key`、`character varying(500)`）。列の値（API キー）には触れず、どのテーブルの列かを確かめます。

> **実行先：pve**

```bash
for CT in 109 310; do
    echo
    echo "===== CT${CT}: NOVEL TARGET COLUMN DEFINITIONS ====="

    pct exec "$CT" -- runuser -u postgres -- psql -X -d novel -P pager=off -c "
SELECT
    n.nspname AS schema_name,
    c.relname AS table_name,
    a.attname AS column_name,
    format_type(a.atttypid, a.atttypmod) AS data_type,
    a.attnotnull AS not_null,
    (d.adbin IS NOT NULL) AS has_default,
    a.attidentity AS identity_type,
    a.attgenerated AS generated_type
FROM pg_attribute a
JOIN pg_class c ON c.oid = a.attrelid
JOIN pg_namespace n ON n.oid = c.relnamespace
LEFT JOIN pg_attrdef d
    ON d.adrelid = a.attrelid
   AND d.adnum = a.attnum
WHERE a.attnum > 0
  AND NOT a.attisdropped
  AND n.nspname NOT IN ('pg_catalog', 'information_schema')
  AND a.attname IN (
      'translator_pool',
      'ollama_api_key',
      'controller_ollama_api_key'
  )
ORDER BY n.nspname, c.relname, a.attnum;
"
done
```

| 列 | CT109 | CT310 |
|---|---|---|
| `translator_pool` | ある | ある |
| `ollama_api_key` | ある | 無い |
| `controller_ollama_api_key` | ある | 無い |

対象は `novel.public.runtime_config` テーブルです。この2列は、開発中のアプリケーションのスキーマの変更による差です（構築の記録では「開発中のもの」として扱いました）。障害やバックアップの壊れではないので、直す対象にしません。

# おわりに

第44部で、バックアップの仕組みを確かめ、復元したデータベースを本番と比べました。

| 確かめたこと | 結果 |
|---|---|
| バックアップのカタログ | LXC 109 の2世代が登録されている |
| ジョブ・起動の依存関係 | `tmpdir: /var/tmp`、TrueNAS を待つサービスが残っている |
| CTID 310 の隔離 | `link_down=1`・`onboot=0`、`eth0` は `DOWN` |
| PostgreSQL 17.11 | 起動し、17個のデータベースに接続できる |
| テーブル・ビューの数 | 17個すべて同じ |
| インデックス・制約・拡張機能 | すべて同じ。無効なインデックスは0 |
| スキーマの定義 | 16個が同じ。`novel` の差は開発中の変更 |

これで、第2巻で用意したバックアップの仕組みは次のようになりました。

| 時刻 | 処理 | 保存先 |
|---|---|---|
| 毎日 02:00 | PostgreSQL の論理バックアップ（17個の DB とグローバルオブジェクト） | TrueNAS の NFS `postgresql/`（日次7・週次4・月次3） |
| 毎日 03:00 | LXC 109 の Proxmox のバックアップ（一時ディレクトリは `/var/tmp`） | TrueNAS の NFS `dump/`（日次7・週次4・月次3） |
| 毎日 04:00・日曜 04:10・1日 04:20 | TrueNAS の ZFS のスナップショット | `backup` データセット（7日・4週・3か月） |
| 起動のとき | TrueNAS の VM 100 と NFSv3 の応答を待ってからマウント | `/mnt/pve/backup` |

CTID 310 は、ネットワークを切ったまま残しておきます。止めるときは第41部の 5.5 の手順で行います。全部のテーブルのデータが同じかどうかや、アプリケーションからの接続までは確かめていません。

第2巻はここまでです。第3巻（第45部〜）では、AI Defense Manager の LLM まわりの仕上げ（LLM に渡す入力の形、VM 230 の固定 IP、出力の検査、API トークンの認証、ログの改ざんの検知、Wazuh のルールの修復）に進みます。
