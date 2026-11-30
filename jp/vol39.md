---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第39部　保存先の登録と定期バックアップの準備"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第39部です。第38部で、TrueNAS の NFS の共有 `/mnt/backup` を `/mnt/pve/backup` にマウントし、Proxmox の root から書き込めることを確かめました。ここでは次のことを行います。

1. 起動のときにも NFS が正しくマウントされるようにする（systemd のマウントのユニットが古い設定のままだったのを直す）
2. Proxmox に、バックアップ専用のストレージ `truenas-backup` として登録する
3. バックアップする VM・LXC と容量を調べ、PostgreSQL のバックアップの方式・世代・時刻を決める
4. LXC 109 の定期バックアップのジョブを、**無効のまま**登録する
5. PostgreSQL の論理バックアップのスクリプトを置く

決めたことは次のとおりです。

| 項目 | 内容 |
|---|---|
| 世代 | 日次7・週次4・月次3 |
| PostgreSQL の論理バックアップ | 毎日 02:00（日本時間） |
| LXC 109 の Proxmox のバックアップ | 毎日 03:00（日本時間） |

この部は、スクリプトを置いたあと、週次・月次の世代に使うハードリンクが NFS で作れるかを試すところまでです。初めてのバックアップの実行と、ジョブ・タイマーの有効化は、第40部・第41部で行います。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）

# 第1章　マウントのユニットを直す

## 1.1　いまの設定

> **実行先：pve**

```bash
echo "===== PROXMOX STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== STORAGE STATUS ====="
pvesm status

echo "===== BACKUP DIRECTORY ====="
findmnt -T /mnt/pve/backup
df -hT /mnt/pve/backup

echo "===== VZDUMP CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi
```

`/mnt/pve/backup` は NFS でマウントされていましたが、Proxmox のストレージにはまだ登録されていません。このマウントがどこで管理されているかを調べます。

```bash
echo "===== FSTAB NFS ENTRIES ====="
grep -nE 'nfs|/mnt/pve/backup' /etc/fstab || true

echo "===== SYSTEMD MOUNT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager

echo "===== MOUNT UNIT FILE ====="
systemctl cat mnt-pve-backup.mount

echo "===== PROXMOX NFS STORAGE REFERENCES ====="
grep -RniE '192\.168\.0\.254|/mnt/backup|/mnt/pve/backup' \
  /etc/pve/storage.cfg /etc/fstab /etc/systemd/system 2>/dev/null
```

`/etc/fstab` には何もなく、`/etc/systemd/system/mnt-pve-backup.mount`（`Description=Mount storage 'backup' under /mnt/pve`）がありました。**このユニットのファイルは、NFS ではなく ext4 のローカルのディスク（UUID `8cab893f-75f0-478d-842b-e94558853d14`）を指していました。**

## 1.2　食い違いを確かめる

```bash
echo "===== KERNEL MOUNT TABLE ====="
grep -E ' /mnt/pve/backup ' /proc/mounts

echo "===== FINDMNT DETAILS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== SYSTEMD MOUNT PROPERTIES ====="
systemctl show mnt-pve-backup.mount \
  -p ActiveState -p SubState -p What -p Where -p Type -p FragmentPath

echo "===== UUID DEVICE CHECK ====="
blkid -U 8cab893f-75f0-478d-842b-e94558853d14

echo "===== BLOCK DEVICE DETAILS ====="
lsblk -o NAME,TYPE,FSTYPE,UUID,SIZE,MOUNTPOINTS
```

実際のマウントは `192.168.0.254:/mnt/backup`（NFS）で、systemd がいま覚えている設定も NFS でした。その UUID のディスクはどこにもありません。

```bash
echo "===== SYSTEMD UNIT SOURCE ====="
systemctl show mnt-pve-backup.mount \
  -p FragmentPath -p SourcePath -p DropInPaths \
  -p What -p Where -p Type -p NeedDaemonReload

echo "===== UNIT FILE AND LINKS ====="
ls -l /etc/systemd/system/mnt-pve-backup.mount
ls -l /etc/systemd/system/multi-user.target.wants/mnt-pve-backup.mount

echo "===== UNIT FILE CONTENT WITH LINE NUMBERS ====="
nl -ba /etc/systemd/system/mnt-pve-backup.mount

echo "===== SYSTEMD UNIT OVERRIDES ====="
find /etc/systemd/system/mnt-pve-backup.mount.d \
  -maxdepth 2 -type f -print 2>/dev/null

echo "===== MOUNT UNIT REFERENCES ====="
grep -RniE 'mnt-pve-backup|192\.168\.0\.254:/mnt/backup' \
  /etc/systemd /run/systemd/generator /run/systemd/transient \
  /etc/pve 2>/dev/null
```

ファイルは5月24日から変わっておらず、`Type=ext4`・`What=/dev/disk/by-uuid/8cab893f-…` のままでした。上書きする設定（drop-in）もありません。

```bash
echo "===== SYSTEMD UNIT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager -l

echo "===== SYSTEMD UNIT TIMESTAMPS ====="
systemctl show mnt-pve-backup.mount \
  -p FragmentPath -p ActiveState -p SubState \
  -p ActiveEnterTimestamp -p StateChangeTimestamp \
  -p InactiveEnterTimestamp -p NeedDaemonReload \
  -p What -p Where -p Type

echo "===== MOUNT UNIT JOURNAL ====="
journalctl -b -u mnt-pve-backup.mount --no-pager -o short-iso

echo "===== ACTUAL KERNEL MOUNT ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== PID 1 MOUNT TABLE ====="
grep ' /mnt/pve/backup ' /proc/1/mountinfo
```

いまの NFS のマウントは正しく動いています（systemd は、手でマウントした NFS を覚えています）。しかし、**このまま再起動すると、ファイルの ext4 の設定が読み込まれます。** ファイルを NFS の設定にそろえます。

> **注意**：ここでは `daemon-reload` も、マウントの解除も、再起動もしません。

## 1.3　ユニットのファイルを NFS にする

いまのファイルをバックアップしてから書き換え、`systemd-analyze verify` で検査します。

```bash
BACKUP="/root/mnt-pve-backup.mount.before-nfs-20261122"

echo "===== BACKUP EXISTENCE CHECK ====="
if [ -e "$BACKUP" ]; then
  echo "ERROR: backup file already exists: $BACKUP"
else
  cp -a /etc/systemd/system/mnt-pve-backup.mount "$BACKUP"
  echo "BACKUP_CREATED=$?"
fi

echo "===== WRITE NFS MOUNT UNIT ====="
if [ -f "$BACKUP" ]; then
  cat > /etc/systemd/system/mnt-pve-backup.mount <<'EOF'
[Unit]
Description=Mount TrueNAS NFS backup storage
Wants=network-online.target
After=network-online.target

[Mount]
What=192.168.0.254:/mnt/backup
Where=/mnt/pve/backup
Type=nfs
Options=defaults,_netdev,vers=3

[Install]
WantedBy=multi-user.target
EOF
  echo "WRITE_EXIT=$?"
else
  echo "WRITE_SKIPPED: backup was not created"
fi

echo "===== VERIFY UNIT SYNTAX ====="
systemd-analyze verify /etc/systemd/system/mnt-pve-backup.mount
echo "VERIFY_EXIT=$?"

echo "===== CURRENT UNIT FILE ====="
cat /etc/systemd/system/mnt-pve-backup.mount
```

バックアップ（`/root/mnt-pve-backup.mount.before-nfs-20261122`）ができ、書き換えたファイルは `VERIFY_EXIT=0` でした。

## 1.4　systemd に読み込ませる

いまの NFS のマウントは動いたままにし、マウントのやり直しや解除はしません。

```bash
echo "===== RELOAD SYSTEMD CONFIGURATION ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo "===== LOADED UNIT CONFIGURATION ====="
systemctl show mnt-pve-backup.mount \
  -p What -p Where -p Type -p ActiveState -p SubState \
  -p NeedDaemonReload -p FragmentPath

echo "===== MOUNT STATUS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== ENABLED AT BOOT ====="
systemctl is-enabled mnt-pve-backup.mount
```

```text
DAEMON_RELOAD_EXIT=0
Where=/mnt/pve/backup
What=192.168.0.254:/mnt/backup
Type=nfs
ActiveState=active
SubState=mounted
NeedDaemonReload=no
===== ENABLED AT BOOT =====
enabled
```

ファイルと動いている設定がそろい、起動のときにも NFS がマウントされます。

# 第2章　Proxmox のストレージに登録する

## 2.1　名前がぶつからないか

ストレージの ID は `truenas-backup` にします。

```bash
echo "===== EXISTING STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo "===== STORAGE ID COLLISION CHECK ====="
if grep -qE '^[[:space:]]*(dir|nfs|pbs|cifs):[[:space:]]+truenas-backup([[:space:]]|$)' /etc/pve/storage.cfg; then
  echo "COLLISION: truenas-backup already exists"
else
  echo "NO_COLLISION"
fi

echo "===== CURRENT STORAGE STATUS ====="
pvesm status
```

`NO_COLLISION` でした。

## 2.2　登録する

すでにある NFS のマウントを使う「ディレクトリ」のストレージとして登録し、Proxmox に二重にマウントさせないようにします。中身は `backup` だけにし（VM のディスクなどには使わない）、`--is_mountpoint 1` を付けます。これで、NFS がマウントされていないときに、ローカルの空のディレクトリへバックアップを書いてしまうことを防ぎます。登録の直前に、マウントの元と種類を確かめ、合っているときだけ登録します。

```bash
echo "===== PRE-REGISTRATION SAFETY CHECK ====="
SOURCE="$(findmnt -n -o SOURCE -T /mnt/pve/backup)"
FSTYPE="$(findmnt -n -o FSTYPE -T /mnt/pve/backup)"

echo "SOURCE=$SOURCE"
echo "FSTYPE=$FSTYPE"

if [ "$SOURCE" = "192.168.0.254:/mnt/backup" ] && \
   [ "$FSTYPE" = "nfs" ] && \
   mountpoint -q /mnt/pve/backup; then

  echo "===== ADD PROXMOX DIRECTORY STORAGE ====="
  pvesm add dir truenas-backup \
    --path /mnt/pve/backup \
    --content backup \
    --is_mountpoint 1 \
    --nodes pve

  echo "===== ADD COMMAND EXIT CODE ====="
  echo "$?"

else
  echo "REGISTRATION_ABORTED: NFS mount verification failed"
fi
```

`SOURCE=192.168.0.254:/mnt/backup`、`FSTYPE=nfs` で、終了コードは `0` でした。

```bash
echo "===== REGISTERED STORAGE CONFIGURATION ====="
grep -A6 -B1 -n 'truenas-backup' /etc/pve/storage.cfg

echo "===== STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo "===== BACKUP CONTENT LIST ====="
pvesm list truenas-backup

echo "===== MOUNTPOINT VERIFICATION ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo "===== BACKUP DIRECTORY CONTENTS ====="
ls -lah /mnt/pve/backup
```

```text
dir: truenas-backup
     path /mnt/pve/backup
     content backup
     is_mountpoint 1
     nodes pve
```

`truenas-backup` は `active` で、空きは約 1.89TiB、バックアップの一覧はまだ空です。`/mnt/pve/backup/dump` もできました。

# 第3章　バックアップする対象を調べる

## 3.1　VM と LXC

```bash
echo "===== VM INVENTORY ====="
qm list

echo "===== LXC INVENTORY (ID BELOW 400) ====="
pct list | awk 'NR == 1 || $1 < 400'

echo "===== VZDUMP CURRENT CONFIGURATION ====="
if [ -f /etc/vzdump.conf ]; then
  cat /etc/vzdump.conf
else
  echo "No /etc/vzdump.conf"
fi

echo "===== BACKUP STORAGE STATUS ====="
pvesm status --storage truenas-backup
```

> **注意**：**VM 100（TrueNAS）は、この NFS の保存先を出しているサーバーそのものです。** 自分の NFS に自分のバックアップを書くと、壊れたときに戻せなくなる（循環する）ため、`truenas-backup` へのバックアップの対象にはしません。TrueNAS 自体の守りは、別に考えます。

## 3.2　ディスクの構成

```bash
echo "===== VM DISK CONFIGURATIONS ====="
for id in 101 102 104 126 220 230; do
  echo
  echo "--- VM $id ---"
  qm config "$id" | grep -E '^(name|boot|bios|machine|scsi[0-9]+|sata[0-9]+|virtio[0-9]+|ide[0-9]+|efidisk[0-9]+|tpmstate[0-9]+|unused[0-9]+):'
done

echo
echo "===== LXC ROOTFS AND MOUNT CONFIGURATIONS ====="
for id in 103 105 107 108 109 111 113 114 115 118 119 120 121 123 129 134 140 141 147 199 200 201 204 205 206 208 209 350; do
  echo
  echo "--- LXC $id ---"
  pct config "$id" | grep -E '^(hostname|rootfs|mp[0-9]+|unused[0-9]+|unprivileged|features):'
done

echo
echo "===== NFS BACKUP STORAGE CONTENT ====="
pvesm list truenas-backup
```

```bash
echo "===== VM 101 BACKUP SETTINGS ====="
qm config 101

echo "===== VM 220 BACKUP SETTINGS ====="
qm config 220

echo "===== VM 230 BACKUP SETTINGS ====="
qm config 230

echo "===== POSTGRESQL LXC 109 ====="
pct config 109

echo "===== NVIDIA LXC 208 ====="
pct config 208

echo "===== OLLAMA LXC 209 ====="
pct config 209

echo "===== NVIDIA HOST DIRECTORY ====="
ls -ld /opt/nvidia-lxc-570
du -sh /opt/nvidia-lxc-570 2>/dev/null
```

| 対象 | 気をつけること |
|---|---|
| VM 220 security-core・VM 230 ai-defense-manager | このシステムの中心。守る優先度が高い |
| LXC 109 postgresql | 追加のマウントなし、50GB。コンテナのバックアップに加えて、DB の論理バックアップも要る |
| VM 101 | GPU を PCI で渡しているため、戻すときは GPU の割り当てとホストのドライバーも確かめ直す |
| VM 220 | `vmbr0` と内部の `vmbr1` の2つのネットワークを使う |
| LXC 208・209 | ホストの `/opt/nvidia-lxc-570`（約72MB）を `mp8` でマウントしている。これは LXC のバックアップに入らないので、別に守る |

## 3.3　実際に使っている容量

```bash
echo "===== QEMU GUEST AGENT STATUS ====="
for id in 101 220 230; do
  echo
  echo "--- VM $id ---"
  if qm agent "$id" ping 2>/dev/null; then
    echo "--- FILESYSTEM USAGE ---"
    qm agent "$id" get-fsinfo
  else
    echo "GUEST_AGENT_UNAVAILABLE"
  fi
done

echo
echo "===== RUNNING LXC ROOT FILESYSTEM USAGE ====="
for id in 103 105 109 111 129 134 200 350; do
  echo
  echo "--- LXC $id ---"
  pct exec "$id" -- df -hP /
done

echo
echo "===== NVIDIA HOST DIRECTORY MOUNT ====="
findmnt -T /opt/nvidia-lxc-570 -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== VZDUMP AVAILABLE OPTIONS ====="
vzdump --help
```

（最後の `vzdump --help` は `Unknown option: help` になります。説明は `man vzdump` で読みます。）

| 対象 | 使っている量 |
|---|---:|
| VM 220 security-core | 約 26.1GiB |
| LXC 103 Prometheus | 1.9GB |
| LXC 105 Grafana | 2.4GB |
| LXC 109 PostgreSQL | 1.7GB |
| LXC 111 Wiki | 2.1GB |
| LXC 129 Open WebUI | 16GB |
| LXC 134 Qdrant | 1.2GB |
| LXC 200 Novel | 39GB |
| LXC 350 easywrider | 59GB |

測れた分だけで約 150GB（圧縮の前）です。VM 101 と 230 は QEMU Guest Agent に答えず、測れませんでした。

# 第4章　PostgreSQL のバックアップの方式

## 4.1　PostgreSQL の様子

```bash
echo "===== POSTGRESQL SERVICE STATUS ====="
pct exec 109 -- pg_isready

echo
echo "===== POSTGRESQL VERSION AND DATABASE SIZES ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -F '|' -c "
SELECT version();
SELECT datname, pg_size_pretty(pg_database_size(datname))
FROM pg_database
WHERE datallowconn
ORDER BY pg_database_size(datname) DESC;
"

echo
echo "===== POSTGRESQL WAL CONFIGURATION ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -F '|' -c "
SHOW archive_mode;
SHOW wal_level;
SHOW max_wal_size;
SHOW data_directory;
"

echo
echo "===== POSTGRESQL WAL DIRECTORY SIZE ====="
pct exec 109 -- runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -At -c "
SELECT pg_size_pretty(COALESCE(SUM(size), 0))
FROM pg_ls_waldir();
"
```

PostgreSQL は 17.11 で、いちばん大きい DB は `agent_memory`（約205MB）、次が `novel`（約78MB）でした。`archive_mode` は `off` で、WAL は約32MB です。

## 4.2　ロール・テーブルスペース・拡張

パスワードの情報は表示しません。

```bash
echo "===== BACKUP TOOL VERSIONS ====="
pct exec 109 -- pg_dump --version
pct exec 109 -- pg_dumpall --version

echo
echo "===== POSTGRESQL ROLES (NO PASSWORD DATA) ====="
pct exec 109 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolreplication, rolcanlogin
FROM pg_roles
ORDER BY rolname;
"

echo
echo "===== TABLESPACES ====="
pct exec 109 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT spcname, pg_tablespace_location(oid) AS location
FROM pg_tablespace
ORDER BY spcname;
"

echo
echo "===== INSTALLED EXTENSIONS PER DATABASE ====="
pct exec 109 -- bash -lc '
runuser -u postgres -- psql -X -d postgres -Atc "
SELECT datname
FROM pg_database
WHERE datallowconn = true AND NOT datistemplate
ORDER BY datname;
" | while IFS= read -r db; do
  echo "--- DATABASE: $db ---"
  runuser -u postgres -- psql -X -d "$db" -Atc "
  SELECT extname || '\'' | version='\'' || extversion
  FROM pg_extension
  ORDER BY extname;
  "
done
'
```

| 項目 | 結果 |
|---|---|
| `pg_dump` / `pg_dumpall` | サーバーと同じ 17.11 |
| ロール | 33（`wazuh_collector` はふつうのログインのロール） |
| テーブルスペース | `pg_default` と `pg_global` だけ |
| 拡張 | `plpgsql` と `vector` 0.8.7（`easywrider`・`postgres`・`vector_db` で使用） |

## 4.3　データの量と NFS の容量

```bash
echo "===== POSTGRESQL DATA DIRECTORY ====="
pct exec 109 -- du -sh /var/lib/postgresql/17/main
pct exec 109 -- du -sh /var/lib/postgresql/17/main/base
pct exec 109 -- du -sh /var/lib/postgresql/17/main/pg_wal

echo
echo "===== PGVECTOR PACKAGE ====="
pct exec 109 -- dpkg-query -W -f='${Package} ${Version}\n' postgresql-17-pgvector 2>/dev/null
pct exec 109 -- ls -l /usr/share/postgresql/17/extension/vector.control

echo
echo "===== NFS BACKUP CAPACITY ====="
findmnt /mnt/pve/backup
df -hP /mnt/pve/backup
pvesm status --storage truenas-backup
```

データは 475MB（`base` 442MB、WAL 33MB）で、pgvector 0.8.7 も入っていました。NFS には約 1.9TB の空きがあります。

## 4.4　LXC 109 のスナップショット

```bash
echo "===== LXC 109 CONFIGURATION ====="
pct config 109

echo
echo "===== LOCAL-LVM STORAGE CONFIGURATION ====="
grep -A8 -B1 '^lvmthin: local-lvm' /etc/pve/storage.cfg

echo
echo "===== LOCAL-LVM STATUS ====="
pvesm status --storage local-lvm

echo
echo "===== BACKUP STORAGE CONFIGURATION ====="
grep -A8 -B1 '^dir: truenas-backup' /etc/pve/storage.cfg

echo
echo "===== BACKUP DIRECTORY ====="
ls -ld /mnt/pve/backup /mnt/pve/backup/dump
```

```bash
echo "===== LVM-THIN POOL CAPACITY ====="
lvs -a -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent

echo
echo "===== LXC 109 ROOTFS VOLUME ====="
lvs -o vg_name,lv_name,lv_attr,lv_size,data_percent,metadata_percent pve/vm-109-disk-0

echo
echo "===== SNAPSHOT CAPABILITY ====="
pvesm status --storage local-lvm
```

LXC 109 は Debian 13 の非特権の LXC で、ディスクは `local-lvm`（LVM-thin）の `pve/vm-109-disk-0` だけです。`local-lvm` は 61.66%、メタデータは 2.18% で、スナップショットの余裕は足ります。

## 4.5　方式を決める

| 対象 | 方式 | 目的 |
|---|---|---|
| PostgreSQL のすべての DB | `pg_dump` のカスタム形式（`-Fc`）で1つずつ | DB ごとに戻せる |
| PostgreSQL のロールなど | `pg_dumpall --globals-only` | ロール・権限を戻せる |
| LXC 109 | Proxmox の `vzdump` の snapshot | OS・PostgreSQL 本体・設定を戻せる |
| pgvector | パッケージと拡張の版を記録 | 戻す先で拡張を用意できる |

> **注意**：`pg_dumpall --globals-only` の出力には、ロールのパスワードのハッシュが入ることがあります。保存するファイルは root だけが読み書きできるようにします。

保存する世代は**日次7・週次4・月次3**にしました（構築時に確かめて決めました）。

# 第5章　スケジュールを決める

## 5.1　いまのジョブ

```bash
echo "===== PROXMOX BACKUP JOBS ====="
if [ -f /etc/pve/jobs.cfg ]; then
  cat /etc/pve/jobs.cfg
else
  echo "NO jobs.cfg"
fi

echo
echo "===== VZDUMP CRON ENTRIES ====="
grep -RniE 'vzdump|pg_dump|pg_dumpall' \
  /etc/cron.d /etc/cron.daily /etc/cron.weekly /etc/cron.monthly \
  /var/spool/cron/crontabs 2>/dev/null

echo
echo "===== BACKUP-RELATED SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager | grep -Ei 'backup|vzdump|postgres|dump'
```

Proxmox のバックアップのジョブも、PostgreSQL の cron も、バックアップのタイマーもありませんでした（`/etc/cron.d/vzdump` は標準のファイルで、中身はコメントだけです）。

時刻は次のように決めました（日本時間）。

| 時刻 | 処理 |
|---|---|
| 毎日 02:00 | PostgreSQL の論理バックアップ |
| 毎日 03:00 | LXC 109 の snapshot のバックアップ |
| 毎週日曜 | その日の分を週次の世代にする |
| 毎月1日 | その日の分を月次の世代にする |

## 5.2　Proxmox の版とバックアップのジョブの機能

```bash
echo "===== PROXMOX VERSION ====="
pveversion -v

echo
echo "===== VZDUMP COMMAND OPTIONS ====="
vzdump 109 --help 2>&1

echo
echo "===== PROXMOX BACKUP API ====="
pvesh get /cluster/backup --output-format json 2>&1

echo
echo "===== SYSTEMD VERSION ====="
systemctl --version | head -1
```

Proxmox VE は 8.4.20、systemd は 252 で、バックアップのジョブは `[]` でした。

```bash
echo "===== VZDUMP MANUAL ====="
if man -w vzdump >/dev/null 2>&1; then
  man -P cat vzdump | col -b | grep -n -A8 -B3 -E 'snapshot|prune-backups|keep-daily|keep-weekly|keep-monthly|storage|mode'
else
  echo "vzdump manual not found"
fi

echo
echo "===== BACKUP JOB API PARAMETERS ====="
pvesh usage /cluster/backup --verbose 2>&1

echo
echo "===== BACKUP JOB API SCHEMA ====="
pvesh get /cluster/backup --output-format json-pretty
```

世代は Proxmox の標準の機能（`--prune-backups 'keep-daily=7,keep-weekly=4,keep-monthly=3'`）で保てます。日・週・月の期間が重なると、実際に残る数は 14 より少なくなることがあります。

## 5.3　時刻の確かめ

```bash
echo "===== HOST TIMEZONE ====="
timedatectl show -p Timezone -p LocalRTC -p NTPSynchronized

echo
echo "===== DAILY 03:00 SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 03:00:00'
```

Proxmox のホストは `Timezone=Asia/Tokyo`、NTP と同期していて、`*-*-* 03:00:00` は毎日 03:00（日本時間）と解釈されました。

# 第6章　LXC 109 のジョブを無効のまま登録する

無効（`--enabled 0`）で登録するので、この操作ではバックアップは行われず、スケジュールも動きません。

> **実行先：pve**

```bash
pvesh create /cluster/backup \
  --id lxc109-daily \
  --node pve \
  --vmid 109 \
  --storage truenas-backup \
  --mode snapshot \
  --compress zstd \
  --prune-backups 'keep-daily=7,keep-weekly=4,keep-monthly=3' \
  --schedule '*-*-* 03:00:00' \
  --enabled 0 \
  --repeat-missed 0 \
  --comment 'LXC 109 daily snapshot backup to TrueNAS'
```

何も表示されずに終わります。登録された内容を確かめます。

```bash
echo "===== REGISTERED BACKUP JOB ====="
pvesh get /cluster/backup --output-format json-pretty

echo
echo "===== BACKUP JOB CONFIGURATION ====="
cat /etc/pve/jobs.cfg
```

| 項目 | 値 |
|---|---|
| 対象 | LXC 109 だけ |
| 保存先 | `truenas-backup` |
| 時刻 | 毎日 03:00 |
| 方式・圧縮 | snapshot・zstd |
| 世代 | `keep-daily=7,keep-monthly=3,keep-weekly=4` |
| 実行の漏れの補い | しない（`repeat-missed 0`） |
| 有効 | `enabled 0`（無効） |

API の答えと `/etc/pve/jobs.cfg` は同じでした。

# 第7章　PostgreSQL の論理バックアップのスクリプト

## 7.1　保存先と道具

```bash
echo "===== BACKUP STORAGE DIRECTORY ====="
find /mnt/pve/backup -maxdepth 2 -printf '%M %u:%g %p\n' | sort

echo
echo "===== STORAGE MOUNT ====="
findmnt /mnt/pve/backup

echo
echo "===== STORAGE CAPACITY ====="
df -h /mnt/pve/backup
```

いまあるのは `/mnt/pve/backup` と `/mnt/pve/backup/dump` だけでした（どちらも `root:root`）。

```bash
echo "===== LXC 109 STATUS ====="
pct status 109

echo
echo "===== POSTGRESQL VERSION AND TIMEZONE ====="
pct exec 109 -- bash -lc '
  pg_dump --version
  pg_dumpall --version
  date "+%Y-%m-%d %H:%M:%S %Z %z"
  timedatectl show -p Timezone 2>/dev/null
'

echo
echo "===== DATABASE LIST ====="
pct exec 109 -- runuser -u postgres -- psql -X -At -d postgres -c "
SELECT datname
FROM pg_database
WHERE datallowconn
  AND NOT datistemplate
ORDER BY datname;
"

echo
echo "===== POSTGRESQL BACKUP TOOL AVAILABILITY ====="
pct exec 109 -- bash -lc '
  command -v pg_dump
  command -v pg_dumpall
  command -v psql
  command -v runuser
'
```

LXC 109 は動いていて、`pg_dump`・`pg_dumpall`・`psql`・`runuser` が使えます。LXC 109 も Proxmox のホストも `Asia/Tokyo` です。テンプレートを除いた DB は17個でした（`agent_db`・`agent_memory`・`aiagent`・`aipmo`・`cerebrum`・`easywrider`・`movie`・`nfaipmo`・`novel`・`orchivio`・`postgres`・`security_workbench`・`tester`・`vector_db`・`winfilemgr`・`writer`・`writers`）。

```bash
echo "===== DATABASE SIZES ====="
pct exec 109 -- runuser -u postgres -- psql -X -P pager=off -d postgres -c "
SELECT
  datname AS database,
  pg_size_pretty(pg_database_size(datname)) AS size
FROM pg_database
WHERE datallowconn
  AND NOT datistemplate
ORDER BY pg_database_size(datname) DESC;
"

echo
echo "===== INSTALLED EXTENSIONS ====="
pct exec 109 -- bash -lc '
for db in $(runuser -u postgres -- psql -X -At -d postgres -c "
  SELECT datname
  FROM pg_database
  WHERE datallowconn AND NOT datistemplate
  ORDER BY datname
"); do
  echo "--- $db ---"
  runuser -u postgres -- psql -X -At -d "$db" -c "
    SELECT extname || E'\'' '\''
           || extversion
    FROM pg_extension
    ORDER BY extname;
  "
done
'

echo
echo "===== PGVECTOR PACKAGE ====="
pct exec 109 -- dpkg-query -W -f='${Package} ${Version}\n' postgresql-17-pgvector
```

17個の DB はあわせて約 450MB で、`vector` の拡張を使うのは `easywrider`・`postgres`・`vector_db` の3つ、パッケージは `postgresql-17-pgvector 0.8.7-1.pgdg13+1` でした。

## 7.2　保存するもの

| ファイル | 内容 |
|---|---|
| `globals.sql` | ロールなど（パスワードのハッシュを含むので root だけが読める） |
| `<DB名>.dump` | DB ごとのカスタム形式のダンプ（17個） |
| `database-list.txt`・`postgresql-version.txt`・`extensions.tsv` | DB の一覧・PostgreSQL の版・拡張と版 |
| `SHA256SUMS` | すべてのファイルのチェックサム |

日次は `daily/<日付>`、週次（日曜）は `weekly/<年-W週>`、月次（1日）は `monthly/<年-月>` で、週次と月次は日次のファイルへのハードリンク（`cp -al`）にして、同じデータを3回保存しないようにします。

## 7.3　名前とディレクトリがぶつからないか

```bash
echo "===== POSTGRESQL BACKUP UNIT COLLISION CHECK ====="
for f in \
  /usr/local/sbin/pg-logical-backup.sh \
  /etc/systemd/system/pg-logical-backup.service \
  /etc/systemd/system/pg-logical-backup.timer
do
  if [ -e "$f" ]; then
    ls -l "$f"
  else
    echo "NOT_EXISTS: $f"
  fi
done

echo
echo "===== DAILY 02:00 JST SCHEDULE VALIDATION ====="
systemd-analyze calendar '*-*-* 02:00:00'

echo
echo "===== EXISTING RELATED SYSTEMD UNITS ====="
systemctl list-unit-files --no-legend | grep -Ei 'postgres.*backup|pg.*backup' || true
```

3つとも `NOT_EXISTS` で、`*-*-* 02:00:00` は毎日 02:00（日本時間）と解釈されました。

```bash
echo "===== BACKUP SCRIPT DIRECTORY ====="
ls -ld /usr/local/sbin

echo
echo "===== BACKUP STORAGE ROOT ====="
ls -ld /mnt/pve/backup
ls -ld /mnt/pve/backup/dump

echo
echo "===== LOCAL LOCK DIRECTORY ====="
ls -ld /run/lock
```

`/usr/local/sbin`・`/mnt/pve/backup`・`/run/lock` とも問題ありませんでした。

## 7.4　スクリプトを置く

スクリプトの安全のための作りは次のとおりです。

- NFS がマウントされていなければ止まる（マウントの元が `192.168.0.254:/mnt/backup` で NFS であることも確かめる）
- 同時に2つ動かないようにロックする（`flock`）
- 一時のディレクトリ（`.staging`）に書き、すべてのチェックサムを作って確かめてから、日次のディレクトリへ移す
- root だけが読み書きできる権限（`umask 077`、ディレクトリは `700`）
- 世代の数を超えた古いものだけを消す

この段階ではスクリプトを置くだけで、DB のダンプはしません。

> **実行先：pve**

```bash
cat > /usr/local/sbin/pg-logical-backup.sh <<'SCRIPT'
#!/bin/bash

# PostgreSQL logical backup for LXC 109
# Run as root on Proxmox host.

PATH=/usr/sbin:/usr/bin:/sbin:/bin
export PATH
umask 077

CTID=109
MOUNT=/mnt/pve/backup
BASE="$MOUNT/postgresql"
DAILY="$BASE/daily"
WEEKLY="$BASE/weekly"
MONTHLY="$BASE/monthly"
STAGING="$BASE/.staging"
LOCK=/run/lock/pg-logical-backup.lock

log() {
    printf '%s %s\n' "$(date '+%F %T %Z')" "$*"
}

fail() {
    log "ERROR: $*"
    exit 1
}

# Prevent concurrent runs.
exec 9>"$LOCK" || fail "Cannot open lock file"
flock -n 9 || fail "Another backup process is running"

# Confirm the expected NFS mount is active.
mountpoint -q "$MOUNT" || fail "Backup mount is unavailable"
findmnt -rn -T "$MOUNT" -o SOURCE,FSTYPE |
    grep -Fq '192.168.0.254:/mnt/backup nfs' ||
    fail "Unexpected backup filesystem"

# Confirm the container is running.
pct status "$CTID" | grep -q 'status: running' ||
    fail "LXC $CTID is not running"

# Prepare directories.
for dir in "$DAILY" "$WEEKLY" "$MONTHLY" "$STAGING"; do
    mkdir -p "$dir" || fail "Cannot create $dir"
    chmod 700 "$dir" || fail "Cannot secure $dir"
done

DATE=$(date '+%F')
WEEK=$(date '+%G-W%V')
MONTH=$(date '+%Y-%m')
DAY=$(date '+%d')

FINAL="$DAILY/$DATE"
WORK="$STAGING/${DATE}-$$"

[ ! -e "$FINAL" ] || fail "Daily backup already exists: $FINAL"

mkdir -m 700 "$WORK" || fail "Cannot create staging directory"

cleanup() {
    if [ -d "$WORK" ]; then
        rm -rf -- "$WORK"
    fi
}
trap cleanup EXIT

log "Starting PostgreSQL logical backup for LXC $CTID"

# Save global objects, including role password hashes.
pct exec "$CTID" -- runuser -u postgres -- \
    pg_dumpall --globals-only > "$WORK/globals.sql" ||
    fail "Global objects dump failed"

# Save database inventory.
pct exec "$CTID" -- runuser -u postgres -- \
    psql -X -At -d postgres -c "
        SELECT datname
        FROM pg_database
        WHERE datallowconn AND NOT datistemplate
        ORDER BY datname;
    " > "$WORK/database-list.txt" ||
    fail "Database inventory query failed"

[ -s "$WORK/database-list.txt" ] ||
    fail "Database inventory is empty"

# Save PostgreSQL version.
pct exec "$CTID" -- runuser -u postgres -- \
    psql -X -At -d postgres -c "SELECT version();" \
    > "$WORK/postgresql-version.txt" ||
    fail "PostgreSQL version query failed"

# Save extension inventory.
while IFS= read -r db; do
    [ -n "$db" ] || continue

    case "$db" in
        *[!A-Za-z0-9_-]*)
            fail "Unexpected database name: $db"
            ;;
    esac

    {
        printf '%s\t' "$db"
        pct exec "$CTID" -- runuser -u postgres -- \
            psql -X -At -F $'\t' -d "$db" -c \
            "SELECT extname, extversion FROM pg_extension ORDER BY extname;" ||
            fail "Extension query failed for $db"
    } >> "$WORK/extensions.tsv" ||
        fail "Cannot write extension inventory"

    log "Dumping database: $db"
    pct exec "$CTID" -- runuser -u postgres -- \
        pg_dump -Fc -d "$db" > "$WORK/${db}.dump" ||
        fail "Database dump failed: $db"

    [ -s "$WORK/${db}.dump" ] ||
        fail "Database dump is empty: $db"

done < "$WORK/database-list.txt"

[ -s "$WORK/globals.sql" ] ||
    fail "Global objects dump is empty"

# Create checksums for all backup files.
(
    cd "$WORK" || exit 1
    find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%f\n' |
        LC_ALL=C sort |
        while IFS= read -r file; do
            sha256sum -- "$file"
        done
) > "$WORK/SHA256SUMS" ||
    fail "Checksum generation failed"

# Verify checksums before publishing the backup.
(
    cd "$WORK" || exit 1
    sha256sum -c SHA256SUMS
) || fail "Checksum verification failed"

# Publish daily backup atomically.
mv "$WORK" "$FINAL" || fail "Cannot publish daily backup"
trap - EXIT
log "Daily backup published: $FINAL"

# Weekly generation: Sunday only.
if [ "$DAY" != "00" ] && [ "$(date '+%u')" = "7" ]; then
    if [ ! -e "$WEEKLY/$WEEK" ]; then
        cp -al "$FINAL" "$WEEKLY/$WEEK" ||
            fail "Cannot create weekly hard-link generation"
        log "Weekly generation created: $WEEK"
    fi
fi

# Monthly generation: first day of month only.
if [ "$DAY" = "01" ]; then
    if [ ! -e "$MONTHLY/$MONTH" ]; then
        cp -al "$FINAL" "$MONTHLY/$MONTH" ||
            fail "Cannot create monthly hard-link generation"
        log "Monthly generation created: $MONTH"
    fi
fi

prune_generations() {
    local dir="$1"
    local keep="$2"
    local remove_list

    remove_list=$(find "$dir" -mindepth 1 -maxdepth 1 -type d \
        -printf '%f\n' | LC_ALL=C sort -r | tail -n "+$((keep + 1))")

    if [ -n "$remove_list" ]; then
        while IFS= read -r name; do
            [ -n "$name" ] || continue
            case "$name" in
                *[!A-Za-z0-9_-]*)
                    fail "Unexpected generation name in $dir: $name"
                    ;;
            esac
            rm -rf -- "$dir/$name" ||
                fail "Cannot prune generation: $dir/$name"
            log "Pruned generation: $dir/$name"
        done <<< "$remove_list"
    fi
}

prune_generations "$DAILY" 7
prune_generations "$WEEKLY" 4
prune_generations "$MONTHLY" 3

log "PostgreSQL logical backup completed successfully"
SCRIPT

chmod 700 /usr/local/sbin/pg-logical-backup.sh

echo "===== SCRIPT PERMISSIONS ====="
stat -c '%A %U:%G %n' /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== SCRIPT SYNTAX CHECK ====="
bash -n /usr/local/sbin/pg-logical-backup.sh
echo "BASH_SYNTAX_EXIT=$?"
```

```text
===== SCRIPT PERMISSIONS =====
-rwx------ root:root /usr/local/sbin/pg-logical-backup.sh

===== SCRIPT SYNTAX CHECK =====
BASH_SYNTAX_EXIT=0
```

スクリプトは root だけが読み・実行できる `700` で置かれ、構文の検査も通りました。**まだ実行はしていません。**

## 7.5　NFS でハードリンクが作れるか

週次・月次の世代は日次のファイルへのハードリンクで作るため、TrueNAS の NFS の上でハードリンクが作れることが前提です。一時のファイルを2つ（元とリンク）作り、同じ inode になるかを確かめて、すぐに消します。バックアップのデータには触りません。

```bash
echo "===== NFS MOUNT DETECTION ====="
findmnt -rn -T /mnt/pve/backup -o SOURCE,FSTYPE
if findmnt -rn -T /mnt/pve/backup -o SOURCE,FSTYPE |
   grep -Fq '192.168.0.254:/mnt/backup nfs'; then
  echo "MOUNT_CHECK=PASS"
else
  echo "MOUNT_CHECK=FAIL"
fi

echo
echo "===== NFS HARDLINK TEST ====="
TEST_FILE="/mnt/pve/backup/.pg-hardlink-test-$$"
LINK_FILE="${TEST_FILE}.link"

cleanup_test() {
  rm -f -- "$TEST_FILE" "$LINK_FILE"
}
trap cleanup_test EXIT

printf 'temporary hardlink test\n' > "$TEST_FILE"

if ln "$TEST_FILE" "$LINK_FILE"; then
  stat -c 'inode=%i links=%h file=%n' "$TEST_FILE" "$LINK_FILE"
  if [ "$(stat -c '%i' "$TEST_FILE")" = "$(stat -c '%i' "$LINK_FILE")" ]; then
    echo "HARDLINK_TEST=PASS"
  else
    echo "HARDLINK_TEST=FAIL"
  fi
else
  echo "HARDLINK_TEST=FAIL"
fi

cleanup_test
trap - EXIT

echo
echo "===== TEST FILE CLEANUP ====="
if [ ! -e "$TEST_FILE" ] && [ ! -e "$LINK_FILE" ]; then
  echo "CLEANUP=PASS"
else
  echo "CLEANUP=FAIL"
fi
```

`MOUNT_CHECK=PASS`・`HARDLINK_TEST=PASS`・`CLEANUP=PASS` であれば、いまの世代の管理の方式のまま進められます。試験の結果は第40部の第1章に載せています（合格でした）。

# おわりに

第39部で、TrueNAS の保存先を Proxmox に登録し、定期のバックアップを準備しました。

| 項目 | 結果 |
|---|---|
| マウントのユニット | `mnt-pve-backup.mount` を ext4（存在しない UUID）から NFS に直した。バックアップ `/root/mnt-pve-backup.mount.before-nfs-20261122`。起動のときも有効 |
| ストレージ | `truenas-backup`（dir、`content backup`、`is_mountpoint 1`）、約 1.89TiB |
| バックアップの対象外 | VM 100（TrueNAS 自身） |
| 世代 | 日次7・週次4・月次3 |
| LXC 109 のジョブ | `lxc109-daily`（毎日 03:00、snapshot、zstd、`truenas-backup`）を**無効のまま**登録 |
| PostgreSQL の論理バックアップ | `/usr/local/sbin/pg-logical-backup.sh`（`700`、構文の検査は合格）を置いた。毎日 02:00 に動かす予定 |
| まだのこと | ハードリンクの試験の結果、systemd のサービスとタイマー、初めての実行、ジョブとタイマーの有効化、復元の試験 |

次の第40部では、ハードリンクの試験の結果を確かめ、PostgreSQL の論理バックアップを systemd で毎日動くようにします。
