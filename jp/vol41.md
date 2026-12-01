---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第41部　LXC 109のバックアップと隔離した復元の試験"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第41部です。第40部で、PostgreSQL の論理バックアップを毎日 02:00 に動くようにしました。ここでは、もう一つのバックアップである **LXC 109 全体の Proxmox のバックアップ**を仕上げ、実際に復元できるかを試します。

1. LXC 109 を TrueNAS の NFS（`truenas-backup`）に初めてバックアップし、アーカイブを確かめる
2. 毎日 03:00 のジョブ `lxc109-daily` を有効にする
3. バックアップのときに出た thin pool の警告を、読み取りだけで調べる
4. バックアップを別の番号の LXC（CTID 310）に、**ネットワークを切ったまま**復元する
5. 復元した PostgreSQL が起動し、17個のデータベース・拡張機能・ロールの権限が戻っていることを確かめる

本番の LXC 109 は止めず、変更もしません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

# 第1章　LXC 109 を初めてバックアップする

## 1.1　実行の前に確かめる

> **実行先：pve**

```bash
echo "===== NFS MOUNT ====="
findmnt -T /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE ====="
pvesm status --storage truenas-backup

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json
```

| 確かめたこと | 結果 |
|---|---|
| TrueNAS の NFS のマウント | 正常 |
| ストレージ `truenas-backup` | `active`、空きは約 1.9TB |
| LXC 109 | `running` |
| 対象 | LXC 109 の rootfs（50GB） |
| 方式・圧縮 | snapshot・zstd |
| 世代 | 日次7・週次4・月次3 |
| 毎日 03:00 のジョブ | `disabled` |

`pvesm status` の途中に `windows_d/windows_d` の VG のエラーが出ますが、これは以前からある別の問題で、今回の `truenas-backup` は `active` です。ここでは触りません。

## 1.2　バックアップを実行する

LXC を止めずに、snapshot の方式で1回だけ実行します。

> **実行先：pve**

```bash
echo "===== START LXC 109 FIRST BACKUP ====="
vzdump 109 \
  --storage truenas-backup \
  --mode snapshot \
  --compress zstd

BACKUP_EXIT=$?
echo
echo "===== BACKUP EXIT CODE ====="
echo "BACKUP_EXIT=$BACKUP_EXIT"

echo
echo "===== BACKUP FILES ====="
ls -lh /mnt/pve/backup/dump/ | tail -20
```

| 項目 | 結果 |
|---|---|
| 終わった時刻 | 2026年11月22日 20:29 |
| 元のデータ量 | 約 1.7GiB |
| 保存したファイル | 約 473MiB（`vzdump-lxc-109-2026_11_22-20_28_42.tar.zst`） |
| かかった時間 | 31秒 |
| 終了コード | `0` |
| 一時スナップショット | 正しく消えた |

ログに thin pool の警告（自動拡張の保護が無い・仮想ボリュームの割り当ての合計が実際の容量を超えている）が出ました。バックアップの失敗ではありません。第3章で調べます。

## 1.3　アーカイブを確かめる

> **実行先：pve**

```bash
BACKUP="/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst"

echo "===== ARCHIVE EXISTENCE ====="
stat "$BACKUP"

echo
echo "===== ZSTD INTEGRITY TEST ====="
zstd -t "$BACKUP"
echo "ZSTD_TEST_EXIT=$?"

echo
echo "===== ARCHIVE CONTENTS ====="
tar --use-compress-program=unzstd -tf "$BACKUP" | head -30
echo "TAR_LIST_EXIT=${PIPESTATUS[0]}"

echo
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== PROXMOX BACKUP JOB STATE ====="
pvesh get /cluster/backup --output-format json

echo
echo "===== POSTGRESQL TIMER STATE ====="
systemctl is-enabled pg-logical-backup.timer
systemctl is-active pg-logical-backup.timer
```

| 確かめたこと | 結果 |
|---|---|
| ファイル | あり、495,241,299 バイト、`root:root` |
| zstd の整合性 | `ZSTD_TEST_EXIT=0` |
| アーカイブの中の一覧 | 読める |
| LXC 109 | `running` |
| PostgreSQL のタイマー | `enabled`・`active` |

`TAR_LIST_EXIT=141` と表示されますが、これは `head -30` が30行を読んだところでパイプを閉じたために `tar` が SIGPIPE を受けたもので、アーカイブの壊れではありません。

# 第2章　毎日 03:00 のジョブを有効にする

登録してあるジョブ `lxc109-daily` の `enabled` だけを `1` にします。ほかの設定は変えません。

> **実行先：pve**

```bash
echo "===== ENABLE LXC 109 BACKUP JOB ====="
pvesh set /cluster/backup/lxc109-daily --enabled 1
echo "ENABLE_EXIT=$?"

echo
echo "===== VERIFY BACKUP JOB ====="
pvesh get /cluster/backup --output-format json

echo
echo "===== VERIFY NEXT RUN ====="
systemd-analyze calendar '*-*-* 03:00:00'

echo
echo "===== VERIFY STORAGE ====="
pvesm status --storage truenas-backup
```

`ENABLE_EXIT=0` で、ジョブが有効になりました。これで2つのバックアップが自動になります。

| 時刻 | バックアップ | 対象 |
|---|---|---|
| 毎日 02:00 | PostgreSQL の論理バックアップ（systemd のタイマー） | LXC 109 の中の17個の DB |
| 毎日 03:00 | Proxmox のバックアップ（`lxc109-daily`、snapshot、zstd） | LXC 109 |

# 第3章　thin pool を調べる

thin pool がいっぱいになると、複数の VM・LXC のディスクの読み書きに影響します。ここでは設定を変えず、いまの状態だけを読みます。

## 3.1　使っている量と自動拡張の設定

> **実行先：pve**

```bash
echo "===== PHYSICAL VOLUMES ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo
echo "===== VOLUME GROUP ====="
vgs -o vg_name,vg_size,vg_free,pv_count,lv_count pve

echo
echo "===== THIN POOL AND LOGICAL VOLUMES ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent,segtype,devices pve

echo
echo "===== THIN POOL AUTOEXTEND CONFIGURATION ====="
lvmconfig --type current activation/thin_pool_autoextend_threshold
lvmconfig --type current activation/thin_pool_autoextend_percent

echo
echo "===== LVM CONFIGURATION FILE ====="
grep -n -E 'thin_pool_autoextend_threshold|thin_pool_autoextend_percent|thin_pool_autoextend' /etc/lvm/lvm.conf

echo
echo "===== LVM MONITOR SERVICE ====="
systemctl is-enabled lvm2-monitor.service
systemctl is-active lvm2-monitor.service

echo
echo "===== DEVICE MAPPER STATUS ====="
dmsetup status
```

thin pool `pve/data` のデータの使用率は **61.69%**、メタデータの使用率は **2.18%** で、すぐに容量が無くなる状態ではありません。自動拡張の設定は無く、VG `pve` の空きは 16GiB でした。

## 3.2　足せる容量があるか

> **実行先：pve**

```bash
echo "===== NVME DISK LAYOUT ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS /dev/nvme0n1

echo
echo "===== PARTITION FREE SPACE ====="
parted -s /dev/nvme0n1 unit GiB print free

echo
echo "===== PVE PHYSICAL VOLUME ====="
pvs --units g -o pv_name,pv_size,pv_free,pv_pe_count,pv_pe_alloc_count /dev/nvme0n1p3

echo
echo "===== PVE THIN POOL ====="
lvs --units g -o lv_name,lv_size,data_percent,metadata_percent,seg_monitor,lv_attr pve/data

echo
echo "===== LVM DEFAULT AUTOEXTEND VALUES ====="
lvmconfig --type default activation/thin_pool_autoextend_threshold
lvmconfig --type default activation/thin_pool_autoextend_percent

echo
echo "===== LVM MONITOR PROCESS ====="
pgrep -a dmeventd
```

```bash
echo "===== ALL PHYSICAL DISKS ====="
lsblk -d -o NAME,SIZE,MODEL,SERIAL,TYPE

echo
echo "===== ALL PARTITIONS ====="
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS

echo
echo "===== ALL VOLUME GROUPS ====="
vgs -o vg_name,vg_size,vg_free,pv_count,lv_count

echo
echo "===== ALL PHYSICAL VOLUMES ====="
pvs -o pv_name,vg_name,pv_size,pv_free

echo
echo "===== PVE THIN POOL DETAILS ====="
lvs -a -o vg_name,lv_name,lv_size,data_percent,metadata_percent,seg_monitor,lv_attr pve
```

NVMe の3番目のパーティションはディスクの最後まで使われていて、まだ割り当てていない領域はありません。ほかの物理ディスクも、それぞれ別の VG に割り当て済みでした。

794GiB の thin pool を 5% 拡張するだけでも約 39.7GiB が必要なので、空きが 16GiB しかない状態で自動拡張を設定するのはやめます。ほかの VG からディスクを流用したり、いまのストレージを縮めたりもしません。PVE 用のディスクを増やす予定はないため、自動拡張は設定しないままにします（使用率は運用マニュアルの点検の項目にしています）。

# 第4章　CTID 310 に復元する

## 4.1　復元の前に確かめる

> **実行先：pve**

```bash
echo "===== TEST CTID 310 AVAILABILITY ====="
pct status 310
qm status 310

echo
echo "===== LOCAL-LVM STORAGE ====="
pvesm status --storage local-lvm

echo
echo "===== RESTORE COMMAND OPTIONS ====="
pct help restore

echo
echo "===== BACKUP ARCHIVE CONFIGURATION ====="
tar --use-compress-program=unzstd -xOf \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  ./etc/vzdump/pct.conf

echo
echo "===== BACKUP ARCHIVE SIZE ====="
du -h /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst
```

| 確かめたこと | 結果 |
|---|---|
| CTID 310 | 使われていない |
| `local-lvm` | `active`、空きは約 304GiB |
| バックアップ | 473MiB |
| バックアップの中の設定 | Debian・2 CPU・4GiB・rootfs 50GiB、非特権 |
| 元の IP アドレス | `192.168.0.151` |

バックアップの中には元の IP アドレスが入っています。そのままネットワークにつなぐと、本番の LXC 109 と IP アドレスが重なります。そこで、ネットワークを切った状態・自動で起動しない状態で復元します。

## 4.2　復元する

> **実行先：pve**

```bash
echo "===== RESTORE LXC 109 TO TEST CTID 310 ====="
pct restore 310 \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst \
  --storage local-lvm \
  --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual \
  --onboot 0 \
  --start 0 \
  --unique 1

RESTORE_EXIT=$?
echo
echo "RESTORE_EXIT=$RESTORE_EXIT"

if [ "$RESTORE_EXIT" -eq 0 ]; then
  echo
  echo "===== RESTORED CONTAINER CONFIGURATION ====="
  pct config 310

  echo
  echo "===== RESTORED CONTAINER STATUS ====="
  pct status 310
fi
```

`RESTORE_EXIT=0` で、CTID 310 の rootfs（50GiB）が作られ、約 1.7GiB のデータが展開されました。コンテナは止まったままです。

ただし、復元したあとの設定には、`--net0` で指定した設定ではなく、**バックアップの中の設定（本番と同じ IP アドレス）が残っていました**（第37部と同じ動きです）。まだ起動していないので、IP アドレスは重なっていません。

## 4.3　ネットワークを切る

起動の前に、CTID 310 の `net0` をはっきり切った設定にします。

> **実行先：pve**

```bash
echo "===== DISABLE TEST CONTAINER NETWORK ====="
pct set 310 --net0 name=eth0,bridge=vmbr0,link_down=1,ip=manual,ip6=manual

echo
echo "===== VERIFY NETWORK CONFIGURATION ====="
pct config 310 | grep -E '^(net[0-9]+|onboot|rootfs):'

echo
echo "===== VERIFY CONTAINER IS STOPPED ====="
pct status 310
```

| 項目 | 状態 |
|---|---|
| `link_down` | `1`（仮想の NIC を切る） |
| IP アドレス | `ip=manual`・`ip6=manual`（本番の IP アドレスは無い） |
| `onboot` | `0` |
| 状態 | `stopped` |

# 第5章　復元した PostgreSQL を確かめる

## 5.1　起動する

ネットワークを切ったまま、CTID 310 だけを起動します。

> **実行先：pve**

```bash
echo "===== START ISOLATED TEST CONTAINER 310 ====="
pct start 310
START_EXIT=$?
echo "START_EXIT=$START_EXIT"

if [ "$START_EXIT" -eq 0 ]; then
  echo
  echo "===== CONTAINER STATUS ====="
  pct status 310

  echo
  echo "===== NETWORK CONFIGURATION ====="
  pct config 310 | grep -E '^(net[0-9]+|onboot):'

  echo
  echo "===== POSTGRESQL CLUSTER STATUS ====="
  pct exec 310 -- pg_lsclusters

  echo
  echo "===== POSTGRESQL SERVICE STATUS ====="
  pct exec 310 -- systemctl is-active postgresql
  echo "SERVICE_STATUS_EXIT=$?"

  echo
  echo "===== POSTGRESQL VERSION ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc "SELECT version();"

  echo
  echo "===== RESTORED DATABASE LIST ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname;"

  echo
  echo "===== RESTORED EXTENSIONS ====="
  pct exec 310 -- runuser -u postgres -- psql -Atqc \
    "SELECT current_database(), extname, extversion FROM pg_extension ORDER BY current_database(), extname;" \
    --dbname=postgres
fi
```

起動は `START_EXIT=0` でした。起動した直後は、SQL の接続が `the database system is starting up` で断られます。

## 5.2　起動が終わるのを確かめる

> **実行先：pve**

```bash
echo "===== POSTGRESQL CLUSTER STATUS ====="
pct exec 310 -- pg_lsclusters

echo
echo "===== POSTGRESQL SERVICE DETAILS ====="
pct exec 310 -- systemctl status postgresql --no-pager -l

echo
echo "===== POSTGRESQL 17 SERVICE DETAILS ====="
pct exec 310 -- systemctl status postgresql@17-main --no-pager -l

echo
echo "===== POSTGRESQL STARTUP LOG ====="
pct exec 310 -- journalctl -u postgresql@17-main -n 80 --no-pager

echo
echo "===== POSTGRESQL SERVER LOG ====="
pct exec 310 -- tail -n 80 /var/log/postgresql/postgresql-17-main.log

echo
echo "===== POSTGRESQL PROCESS ====="
pct exec 310 -- ps -eo pid,ppid,stat,etime,args | grep -E '[p]ostgres|[p]ostmaster'

echo
echo "===== POSTGRESQL READINESS ====="
pct exec 310 -- pg_isready -h /var/run/postgresql -p 5432
```

ログの最後に `database system is ready to accept connections` があり、`pg_isready` も `accepting connections` を返しました。ログの `automatic recovery in progress` は、バックアップの時点で終わっていなかった WAL を戻した動きで、そのあとにリカバリの完了と接続の受け付けの開始が記録されています。

`systemctl is-active postgresql` が `inactive` と出ることがありますが、Debian では親のサービス `postgresql.service` は `active (exited)` となる作りで、実際のクラスタのサービスは `postgresql@17-main.service` です。異常ではありません。

## 5.3　データベースと拡張機能

> **実行先：pve**

```bash
echo "===== POSTGRESQL VERSION ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -Atqc \
  "SELECT version();"

echo
echo "===== DATABASE INVENTORY ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT datname, pg_size_pretty(pg_database_size(datname)) AS size
   FROM pg_database
   WHERE datallowconn AND NOT datistemplate
   ORDER BY datname;"

echo
echo "===== CONNECTIVITY TEST FOR ALL DATABASES ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  printf "%-24s " "$db"
  runuser -u postgres -- psql -X -d "$db" -Atqc \
    "SELECT current_database() || E'\'' : CONNECTED'\'';" 2>&1
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'

echo
echo "===== INSTALLED EXTENSIONS BY DATABASE ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  echo "--- $db ---"
  runuser -u postgres -- psql -X -d "$db" -P pager=off -c \
    "SELECT extname, extversion FROM pg_extension ORDER BY extname;"
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'
```

- PostgreSQL 17.11 が起動し、17個すべてのデータベースに接続できた
- `easywrider`・`postgres`・`vector_db` の3つで `vector 0.8.7`
- ほかのデータベースは `plpgsql 1.0`
- データベースの大きさも、元の記録と合っている

## 5.4　ロールと権限

パスワードのハッシュは表示しません。

> **実行先：pve**

```bash
echo "===== ROLE INVENTORY (NO PASSWORD DATA) ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT rolname, rolsuper, rolinherit, rolcreaterole,
          rolcreatedb, rolcanlogin, rolreplication, rolbypassrls
   FROM pg_roles
   ORDER BY rolname;"

echo
echo "===== WAZUH_COLLECTOR ROLE ATTRIBUTES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT rolname, rolsuper, rolinherit, rolcreaterole,
          rolcreatedb, rolcanlogin, rolreplication, rolbypassrls
   FROM pg_roles
   WHERE rolname = 'wazuh_collector';"

echo
echo "===== WAZUH_COLLECTOR ROLE MEMBERSHIPS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT parent.rolname AS granted_role
   FROM pg_auth_members m
   JOIN pg_roles parent ON parent.oid = m.roleid
   JOIN pg_roles member ON member.oid = m.member
   WHERE member.rolname = 'wazuh_collector';"

echo
echo "===== WAZUH_COLLECTOR TABLE PRIVILEGES ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  echo "--- $db ---"
  runuser -u postgres -- psql -X -d "$db" -P pager=off -c \
    "SELECT table_schema, table_name, privilege_type
     FROM information_schema.role_table_grants
     WHERE grantee = '\''wazuh_collector'\''
     ORDER BY table_schema, table_name, privilege_type;"
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'

echo
echo "===== WAZUH_COLLECTOR DATABASE CONNECT PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT datname,
          has_database_privilege('wazuh_collector', datname, 'CONNECT') AS can_connect
   FROM pg_database
   WHERE datallowconn AND NOT datistemplate
   ORDER BY datname;"
```

`wazuh_collector` は `SUPERUSER`・`CREATEDB`・`CREATEROLE`・`REPLICATION`・`INHERIT` がすべて無効で、所属するロールもありませんでした。テーブルの権限は `security_workbench.incident.alert_events` の `INSERT` だけです。

`information_schema.role_table_grants` だけでは、PUBLIC を通した権限や列ごとの権限まではわからないので、実効の権限も確かめます。

> **実行先：pve**

```bash
echo "===== EFFECTIVE TABLE PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'SELECT') AS can_select,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'INSERT') AS can_insert,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'UPDATE') AS can_update,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'DELETE') AS can_delete,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'TRUNCATE') AS can_truncate,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'REFERENCES') AS can_references,
     has_table_privilege('wazuh_collector', 'incident.alert_events', 'TRIGGER') AS can_trigger;"

echo
echo "===== EFFECTIVE SCHEMA PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT
     has_schema_privilege('wazuh_collector', 'incident', 'USAGE') AS can_use_schema,
     has_schema_privilege('wazuh_collector', 'incident', 'CREATE') AS can_create_in_schema;"

echo
echo "===== COLUMN-LEVEL PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT table_schema, table_name, column_name, privilege_type
   FROM information_schema.column_privileges
   WHERE grantee = 'wazuh_collector'
   ORDER BY table_schema, table_name, column_name, privilege_type;"

echo
echo "===== EFFECTIVE PRIVILEGES ON ALL TABLES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d security_workbench -P pager=off -c \
  "SELECT n.nspname AS schema_name, c.relname AS table_name,
          has_table_privilege('wazuh_collector', c.oid, 'SELECT') AS can_select,
          has_table_privilege('wazuh_collector', c.oid, 'INSERT') AS can_insert,
          has_table_privilege('wazuh_collector', c.oid, 'UPDATE') AS can_update,
          has_table_privilege('wazuh_collector', c.oid, 'DELETE') AS can_delete
   FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE c.relkind IN ('r','p')
     AND n.nspname NOT IN ('pg_catalog','information_schema')
   ORDER BY n.nspname, c.relname;"
```

| 対象 | 結果 |
|---|---|
| `incident.alert_events` の INSERT | 許可 |
| SELECT・UPDATE・DELETE | 不許可 |
| TRUNCATE・REFERENCES・TRIGGER | 不許可 |
| `incident` スキーマの USAGE | 許可 |
| `incident` スキーマの CREATE | 不許可 |
| 列ごとの権限 | 決めた14列への INSERT だけ |

全部のテーブルを対象にした検査でも、`incident.alert_events` 以外に権限はありませんでした。復元した `wazuh_collector` は、意図どおり INSERT だけの構成です。

> **参考：** ロールの一覧には `SUPERUSER` を持つロール（`agent_user`・`aiagent` など）もありますが、`wazuh_collector` とは別の話なので、この試験では変えていません。

## 5.5　CTID 310 を止める

検証が終わったので、CTID 310 を止めます。削除はせず、復元の検証用に残します。

> **実行先：pve**

```bash
echo "===== SHUTDOWN RESTORE TEST CONTAINER ====="
pct shutdown 310 --timeout 60
SHUTDOWN_EXIT=$?
echo "SHUTDOWN_EXIT=$SHUTDOWN_EXIT"

echo
echo "===== VERIFY CONTAINER STATUS ====="
pct status 310

echo
echo "===== VERIFY ISOLATION AND AUTOSTART ====="
pct config 310 | grep -E '^(hostname|onboot|net0|rootfs):'

echo
echo "===== VERIFY PRODUCTION CONTAINER 109 ====="
pct status 109
```

CTID 310 は止まり、`link_down=1`・`onboot=0` のままです。本番の CTID 109 は `running` のままでした。

# おわりに

第41部で、LXC 109 の Proxmox のバックアップを動かし、隔離した環境に復元できることを確かめました。

| 確かめたこと | 結果 |
|---|---|
| TrueNAS の NFS へのバックアップ | 合格（473MiB、31秒） |
| アーカイブの zstd の整合性 | 合格 |
| 毎日 03:00 のジョブ | 有効 |
| thin pool | 使用率 61.69%。足せる容量が無いので自動拡張は保留 |
| CTID 310 への復元 | 合格（ネットワークを切ったまま） |
| PostgreSQL 17.11 の起動・自動リカバリ | 合格 |
| 17個のデータベースへの接続 | 17/17 合格 |
| pgvector 0.8.7 | 3つの DB で確認 |
| `wazuh_collector` の最小の権限 | 合格 |
| 本番の CTID 109 | 動いたまま |

次の第42部では、バックアップのファイルそのものの読み取りの権限を点検し、保存先の TrueNAS で ZFS のスナップショットを取るようにします。
