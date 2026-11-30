---
title: "AI自律型サイバー防御システム 構築マニュアル 第2巻"
subtitle: "第43部　再起動のあとのバックアップ障害と復旧"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第2巻の第43部です。第42部までで、3つの定期の処理（PostgreSQL の論理バックアップ 02:00、LXC 109 のバックアップ 03:00、TrueNAS の ZFS のスナップショット 04:00）を用意しました。ここでは、11月23日の朝に最初の定期の実行の結果を確かめたところで見つかった、2つの別々の問題を直します。

| 問題 | 起きたこと | 原因 | 対策 |
|---|---|---|---|
| 1 | 06:50 に Proxmox が再起動したあと、NFS がマウントされていなかった | NFS のマウントが、TrueNAS の VM 100 が起動する前に始まり、90秒でタイムアウトした | TrueNAS の起動と NFS の応答を待ってからマウントするサービスを足す |
| 2 | 03:00 の LXC 109 のバックアップが `Permission denied` で失敗した | 非特権の LXC のファイルを読む `tar` は UID 100000 で動くが、一時ディレクトリが root だけの NFS の `dump/` の下に作られた | ジョブ `lxc109-daily` の一時ディレクトリを、Proxmox のローカルの `/var/tmp` にする |

02:00 の PostgreSQL のバックアップは成功していました。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **pve**：Proxmox のホスト（root）
- TrueNAS の API のコマンドは、実行のたびに TrueNAS の root のパスワードを聞かれます。端末に入力し、ほかには書かないでください。

# 第1章　11月23日の結果を確かめる

## 1.1　3つの定期の処理

11月23日 08:58 に、ログ・保存したファイル・ZFS のスナップショットを読みます。

> **実行先：pve**

```bash
echo "===== CURRENT TIME ====="
date '+%Y-%m-%d %H:%M:%S %Z'

echo
echo "===== POSTGRESQL BACKUP RESULT ====="
systemctl show pg-logical-backup.service \
  -p Result -p ExecMainCode -p ExecMainStatus -p ExecMainStartTimestamp -p ExecMainExitTimestamp

journalctl -u pg-logical-backup.service \
  --since "2026-11-23 00:00:00" \
  --no-pager -o short-iso

echo
echo "===== POSTGRESQL BACKUP GENERATIONS ====="
find /mnt/pve/backup/postgresql \
  -mindepth 2 -maxdepth 2 -type d \
  -printf '%TY-%Tm-%Td %TH:%TM %p\n' 2>/dev/null | sort

echo
echo "===== TODAY'S POSTGRESQL CHECKSUM ====="
if [ -f /mnt/pve/backup/postgresql/daily/2026-11-23/SHA256SUMS ]; then
  cd /mnt/pve/backup/postgresql/daily/2026-11-23
  sha256sum -c SHA256SUMS
else
  echo "TODAY_BACKUP_NOT_FOUND"
fi

echo
echo "===== LXC 109 BACKUP ARCHIVES ====="
find /mnt/pve/backup/dump -maxdepth 1 -type f \
  -name 'vzdump-lxc-109-*' \
  -printf '%TY-%Tm-%Td %TH:%TM %s %p\n' | sort

echo
echo "===== PROXMOX LXC 109 TASK HISTORY ====="
pvenode task list --vmid 109 --limit 10

echo
echo "===== TODAY'S ZFS SNAPSHOTS ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 30 \
  --user root \
  https://192.168.0.254/api/v2.0/zfs/snapshot |
jq -r '.[] | select(.name | startswith("backup@") or startswith("backup/")) |
  ["NAME=\(.name)", "CREATED=\(.creation // "unknown")"] | join(" | ")'
```

PostgreSQL の論理バックアップは 02:01 に17個のデータベースのダンプを終え、`Result=success` でした。一方、次のことが見つかりました。

- `/mnt/pve/backup/postgresql` の世代の一覧が空
- `/mnt/pve/backup/dump` が無い
- LXC 109 の 03:00 のバックアップの記録が `ERR`

## 1.2　NFS がマウントされているか

> **実行先：pve**

```bash
echo "===== NFS MOUNT STATUS ====="
findmnt -T /mnt/pve/backup
mountpoint /mnt/pve/backup
systemctl status mnt-pve-backup.mount --no-pager -l

echo
echo "===== BACKUP PATH STATUS ====="
ls -ld /mnt/pve/backup
ls -la /mnt/pve/backup
df -hT /mnt/pve/backup

echo
echo "===== PROXMOX STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo
echo "===== FAILED LXC 109 BACKUP TASK LOG ====="
pvenode task log 'UPID:pve:0010D698:00B3FB4F:6B032DA9:vzdump:109:root@pam:'

echo
echo "===== NFS MOUNT UNIT JOURNAL ====="
journalctl -u mnt-pve-backup.mount \
  --since "2026-11-23 01:30:00" \
  --no-pager -o short-iso
```

NFS はマウントされていませんでした。`mnt-pve-backup.mount` は 06:50:27 にマウントを始め、06:51:57 にタイムアウトして失敗していました。いま見えているのは、マウントポイントの下のローカルの空のディレクトリです。TrueNAS の上のバックアップが消えたわけではありません。

> **注意：** マウントされていない間は、ローカルの `/mnt/pve/backup` にファイルを作らないでください。

# 第2章　NFS がマウントされなかった原因

## 2.1　TrueNAS とログ

> **実行先：pve**

```bash
echo "===== NETWORK ROUTE TO TRUENAS ====="
ip route get 192.168.0.254

echo
echo "===== TRUENAS PING ====="
ping -c 3 -W 2 192.168.0.254

echo
echo "===== RPC SERVICES ====="
if command -v rpcinfo >/dev/null 2>&1; then
  timeout 10 rpcinfo -p 192.168.0.254
else
  echo "rpcinfo command not installed"
fi

echo
echo "===== NFS EXPORTS ====="
if command -v showmount >/dev/null 2>&1; then
  timeout 10 showmount -e 192.168.0.254
else
  echo "showmount command not installed"
fi

echo
echo "===== TRUENAS HTTPS API ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 15 \
  --user root \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  https://192.168.0.254/api/v2.0/system/version
```

TrueNAS への ping は損失0%、RPC（NFSv3・mountd）は応答し、`/mnt/backup` を公開していました。TrueNAS の API も `HTTP 200` でした。TrueNAS 全体や NFS のサービスが止まっているわけではありません。

> **実行先：pve**

```bash
echo "===== NFS KERNEL LOG ====="
journalctl -k --since "2026-11-23 01:30:00" --no-pager \
  | grep -Ei 'nfs|rpc|mount|not responding|timed out|server' \
  | tail -n 150

echo
echo "===== NFS SYSTEMD MOUNT LOG ====="
journalctl -u mnt-pve-backup.mount \
  --since "2026-11-23 01:30:00" \
  --no-pager -o short-iso

echo
echo "===== NFS CLIENT MOUNT STATUS ====="
if command -v nfsstat >/dev/null 2>&1; then
  nfsstat -m
else
  echo "nfsstat command not installed"
fi

echo
echo "===== NFS CLIENT SERVER STATE ====="
for f in /proc/fs/nfsfs/servers /proc/fs/nfsfs/volumes; do
  if [ -r "$f" ]; then
    echo "--- $f ---"
    cat "$f"
  else
    echo "$f not available"
  fi
done
```

カーネルのログから、**Proxmox のホストが 11月23日 06:50:22 ごろに起動し直していた**ことがわかりました。再起動の理由はわかっていません。

## 2.2　起動のときのネットワーク

> **実行先：pve**

```bash
echo "===== PVE UPTIME ====="
uptime
who -b

echo
echo "===== NETWORK INTERFACES ====="
ip -br address
ip route

echo
echo "===== NETWORK ONLINE TARGET ====="
systemctl status network-online.target --no-pager
systemctl show network-online.target -p ActiveState -p ActiveEnterTimestamp

echo
echo "===== NETWORK SERVICES ====="
systemctl status networking.service --no-pager
systemctl status systemd-networkd.service --no-pager

echo
echo "===== BOOT NETWORK JOURNAL ====="
journalctl -b --since "2026-11-23 06:49:30" --until "2026-11-23 06:53:30" --no-pager -o short-iso | grep -Ei 'network|vmbr|eno|link|carrier|dhcp|online|nfs|rpc|mount'

echo
echo "===== NFS MOUNT UNIT ====="
systemctl cat mnt-pve-backup.mount

echo
echo "===== RPC STATD STATUS ====="
systemctl status rpc-statd.service --no-pager
```

`networking.service` は 06:50:27 に終わり、`network-online.target` も同じ時刻に届いていました。物理の NIC `eno1` のリンクが上がったのは 06:50:29 で、マウントの開始はその約2秒前でした。

## 2.3　ホストの負荷

> **実行先：pve**

```bash
echo "===== LOAD AND CPU ====="
uptime
nproc
vmstat 1 5

echo
echo "===== TOP CPU PROCESSES ====="
ps -eo pid,ppid,stat,pcpu,pmem,etime,comm,args --sort=-pcpu | head -25

echo
echo "===== PROCESSES IN UNINTERRUPTIBLE SLEEP ====="
ps -eo pid,ppid,stat,wchan:32,etime,comm,args | awk '$3 ~ /^D/ {print}' | head -40

echo
echo "===== SYSTEMD JOBS ====="
systemctl list-jobs --no-pager

echo
echo "===== DISK IO SUMMARY ====="
iostat -xz 1 3

echo
echo "===== RECENT KERNEL STORAGE ERRORS ====="
journalctl -k -b --since "2026-11-23 06:50:00" --no-pager | grep -Ei 'I/O error|reset|timeout|blocked for more|hung task|buffer I/O|nvme|ata.*error|ext4.*error' | tail -60
```

ロードアベレージは約137、64個の論理 CPU に対して実行待ち（`vmstat` の `r`）が132〜146ありました。I/O 待ちは 0% で、目立っていたのは VM 101（`ollama-gpu`）と、その中で動く複数の `llama-server` でした。構築の記録では、ここで負荷の高すぎた LXC（このシステムとは関係のないもの）を止め、ロードアベレージは 39 まで下がりました。NFS の問題とは別の話として扱います。

## 2.4　TrueNAS の VM が起動した時刻

> **実行先：pve**

```bash
echo "===== VM100 STATUS AND CONFIG ====="
qm status 100
qm config 100 | grep -E '^(onboot|startup|boot|cores|sockets|memory):'

echo
echo "===== VM100 PROCESS START TIME ====="
ps -p 8278 -o pid,lstart,etime,stat,pcpu,comm

echo
echo "===== VM100 QEMU START JOURNAL ====="
journalctl -b --no-pager | grep -E '100 \(TrueNAS\)|vm-100|VM 100|qmstart|QEMU.*100' | head -60

echo
echo "===== NETWORK ONLINE SERVICES ====="
systemctl status networking.service network-online.target --no-pager -l
systemctl status ifupdown-wait-online.service --no-pager -l

echo
echo "===== NETWORK ONLINE UNIT CONFIGURATION ====="
systemctl cat networking.service
systemctl cat ifupdown-wait-online.service

echo
echo "===== NFS MOUNT UNIT CONFIGURATION ====="
systemctl cat mnt-pve-backup.mount
```

```bash
echo "===== PVE GUEST STARTUP SERVICE ====="
systemctl status pve-guests.service --no-pager -l
systemctl cat pve-guests.service

echo
echo "===== PVE GUEST STARTUP SERVICE DEPENDENCIES ====="
systemctl show pve-guests.service \
  -p After -p Before -p Wants -p Requires -p Type -p TimeoutStartUSec

echo
echo "===== VM100 STARTUP OPTIONS ====="
qm config 100 | grep -E '^(onboot|startup|boot|cores|sockets|memory):'

echo
echo "===== VM STARTUP TASK TIMELINE ====="
journalctl -b --no-pager | grep -E 'Starting VM 100|VM 100 started|start VM 100|starting task.*qmstart:100|Started pve-guests'

echo
echo "===== MOUNT UNIT DEPENDENCIES ====="
systemctl show mnt-pve-backup.mount \
  -p After -p Before -p Wants -p Requires -p TimeoutUSec -p JobTimeoutUSec

echo
echo "===== CURRENT NFS RPC READINESS ====="
timeout 5 rpcinfo -t 192.168.0.254 100005 3
timeout 5 rpcinfo -t 192.168.0.254 100003 3
```

| 時刻 | できごと |
|---|---|
| 06:50:27 | `network-online.target` に届き、NFS のマウントを始めた |
| 06:50:29 | `eno1` のリンクが上がった |
| 06:51:57 | NFS のマウントが90秒でタイムアウト |
| 06:54:12 | TrueNAS の VM 100 が起動 |
| 07:21:17 | `pve-guests.service` が全部のゲストを起動し終えた |

NFS のマウントを始めたとき、**保存先の TrueNAS の VM はまだ起動していませんでした**。これがタイムアウトの直接の理由です。

## 2.5　対策の方針

`pve-guests.service` の完了を待つ方式は使いません。今回の起動ではゲストを全部起動するまでに約29分かかり、バックアップの保存先を使えるまでが遅くなりすぎるからです。また、VM の起動の処理が終わっても、TrueNAS の中の NFS が使えるようになるまでには時間がかかります。そこで次のようにします。

1. マウントの前に、TrueNAS の VM 100 が起動しているかを確かめる
2. 起動するまで待つ
3. TrueNAS の NFSv3 の RPC（mountd と NFS）が応答するまで繰り返す
4. 両方が応答したときだけ、マウントする
5. 決めた時間（900秒）の中で用意ができなければマウントを失敗させる。`is_mountpoint 1` によって、ローカルのディレクトリに間違えて書き込むことは防がれたまま

# 第3章　TrueNAS を待ってからマウントする

## 3.1　待つスクリプトとサービスを置く

次の3つを置きます。マウントの実行や VM の再起動はしません。

| ファイル | 役割 |
|---|---|
| `/usr/local/sbin/truenas-nfs-ready.sh` | VM 100 の起動と NFSv3 の RPC の応答を待つ（最大900秒、5秒ごと） |
| `/etc/systemd/system/truenas-nfs-ready.service` | 上のスクリプトを oneshot で動かす |
| `/etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf` | マウントを上のサービスのあとにする（`Requires`・`After`） |

> **実行先：pve**

```bash
BACKUP_DIR="/root/nfs-config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo "===== BACKUP EXISTING CONFIGURATION ====="
for f in \
  /etc/systemd/system/mnt-pve-backup.mount \
  /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf \
  /etc/systemd/system/truenas-nfs-ready.service \
  /usr/local/sbin/truenas-nfs-ready.sh
do
  if [ -e "$f" ]; then
    cp -a --parents "$f" "$BACKUP_DIR/"
    echo "BACKED_UP: $f"
  else
    echo "NOT_EXISTED: $f"
  fi
done
echo "BACKUP_DIR=$BACKUP_DIR"

echo
echo "===== INSTALL READINESS SCRIPT ====="
cat > /usr/local/sbin/truenas-nfs-ready.sh <<'EOF'
#!/bin/bash

TRUENAS_IP="192.168.0.254"
VMID="100"
TIMEOUT_SECONDS=900
INTERVAL_SECONDS=5
DEADLINE=$(( $(date +%s) + TIMEOUT_SECONDS ))

echo "Waiting for TrueNAS VM ${VMID} and NFSv3 readiness."

while [ "$(date +%s)" -lt "$DEADLINE" ]; do
    VM_STATUS="$(qm status "$VMID" 2>/dev/null)"

    if [[ "$VM_STATUS" == *"status: running"* ]]; then
        echo "TrueNAS VM ${VMID} is running."

        if timeout 5 rpcinfo -t "$TRUENAS_IP" 100005 3 >/dev/null 2>&1 &&
           timeout 5 rpcinfo -t "$TRUENAS_IP" 100003 3 >/dev/null 2>&1; then
            echo "TrueNAS NFSv3 mountd and NFS RPC are ready."
            exit 0
        fi

        echo "NFSv3 RPC services are not ready yet."
    else
        echo "Waiting for TrueNAS VM ${VMID}: ${VM_STATUS:-status unavailable}"
    fi

    sleep "$INTERVAL_SECONDS"
done

echo "ERROR: TrueNAS/NFSv3 readiness timeout after ${TIMEOUT_SECONDS}s." >&2
exit 1
EOF
chmod 0755 /usr/local/sbin/truenas-nfs-ready.sh

echo
echo "===== INSTALL SYSTEMD READINESS SERVICE ====="
cat > /etc/systemd/system/truenas-nfs-ready.service <<'EOF'
[Unit]
Description=Wait for TrueNAS VM and NFSv3 readiness
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/truenas-nfs-ready.sh
TimeoutStartSec=16min
EOF

echo
echo "===== INSTALL NFS MOUNT DEPENDENCY ====="
mkdir -p /etc/systemd/system/mnt-pve-backup.mount.d
cat > /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf <<'EOF'
[Unit]
Requires=truenas-nfs-ready.service
After=truenas-nfs-ready.service
EOF

echo
echo "===== SCRIPT SYNTAX CHECK ====="
bash -n /usr/local/sbin/truenas-nfs-ready.sh
echo "BASH_SYNTAX_EXIT=$?"

echo
echo "===== RELOAD SYSTEMD ====="
systemctl daemon-reload
echo "DAEMON_RELOAD_EXIT=$?"

echo
echo "===== VERIFY SYSTEMD UNIT FILES ====="
systemd-analyze verify \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount

echo
echo "===== VERIFY MOUNT DEPENDENCIES ====="
systemctl show mnt-pve-backup.mount -p Requires -p After -p Wants
systemctl show truenas-nfs-ready.service -p Type -p TimeoutStartUSec -p ExecStart

echo
echo "===== VERIFY INSTALLED FILES ====="
ls -l \
  /usr/local/sbin/truenas-nfs-ready.sh \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount.d/10-truenas-readiness.conf
```

構文の検査と依存関係の反映はできましたが、最初の退避の処理で `cp --parents` がエラーになり、元のマウントの設定の控えが作れたかを確かめられませんでした（元の設定は変わっていません）。

## 3.2　元の設定を控え、スクリプトを試す

元のマウントの設定を別の名前で確実に保存し、待つスクリプトをマウントなしで実行します。

> **実行先：pve**

```bash
BACKUP_DIR="/root/nfs-config-backup-20261123-091709"

echo "===== CREATE VERIFIED BACKUP OF ORIGINAL MOUNT UNIT ====="
install -D -m 0644 \
  /etc/systemd/system/mnt-pve-backup.mount \
  "$BACKUP_DIR/original-mnt-pve-backup.mount"

cmp -s \
  /etc/systemd/system/mnt-pve-backup.mount \
  "$BACKUP_DIR/original-mnt-pve-backup.mount"
echo "ORIGINAL_CONFIG_BACKUP_MATCH=$?"

echo
echo "===== VERIFY ORIGINAL MOUNT CONFIGURATION ====="
cat "$BACKUP_DIR/original-mnt-pve-backup.mount"

echo
echo "===== VERIFY READINESS SCRIPT CONTENT ====="
sed -n '1,200p' /usr/local/sbin/truenas-nfs-ready.sh

echo
echo "===== VERIFY SYSTEMD CONFIGURATION SYNTAX ====="
systemd-analyze verify \
  /etc/systemd/system/truenas-nfs-ready.service \
  /etc/systemd/system/mnt-pve-backup.mount
echo "SYSTEMD_VERIFY_EXIT=$?"

echo
echo "===== RUN READINESS CHECK ONLY (NO MOUNT) ====="
 /usr/local/sbin/truenas-nfs-ready.sh
echo "READINESS_CHECK_EXIT=$?"

echo
echo "===== VERIFY BACKUP FILE ====="
ls -l "$BACKUP_DIR/original-mnt-pve-backup.mount"
sha256sum \
  "$BACKUP_DIR/original-mnt-pve-backup.mount" \
  /etc/systemd/system/mnt-pve-backup.mount
```

| 確かめたこと | 結果 |
|---|---|
| 元のマウントの設定の控え | SHA256 が一致 |
| `systemd-analyze verify` | `0` |
| 待つスクリプト | `0` |
| TrueNAS の VM 100 | 起動している |
| NFSv3 の mountd・NFS の RPC | 両方とも応答 |

## 3.3　マウントを試す

systemd を通して1回だけマウントし、書き込み・読み出し・削除を試します。バックアップのジョブは動かしません。

> **実行先：pve**

```bash
echo "===== PRE-MOUNT SAFETY CHECK ====="
findmnt -T /mnt/pve/backup
mountpoint -q /mnt/pve/backup
echo "ALREADY_MOUNTED=$?"

echo
echo "===== CHECK STORAGE ACTIVATION BEFORE MOUNT ====="
pvesm status --storage truenas-backup

echo
echo "===== START NFS MOUNT THROUGH SYSTEMD ====="
systemctl start mnt-pve-backup.mount
MOUNT_EXIT=$?
echo "MOUNT_START_EXIT=$MOUNT_EXIT"

echo
echo "===== VERIFY ACTUAL MOUNT SOURCE ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS
mountpoint -q /mnt/pve/backup
echo "IS_MOUNTPOINT=$?"

echo
echo "===== VERIFY NFS STORAGE STATUS ====="
pvesm status --storage truenas-backup

echo
echo "===== VERIFY READ AND WRITE ACCESS ====="
if mountpoint -q /mnt/pve/backup; then
  TEST_FILE="/mnt/pve/backup/.pve-nfs-write-test-$(date +%s)"
  if printf 'PVE NFS write test\n' > "$TEST_FILE"; then
    echo "WRITE_TEST=PASS"
    cat "$TEST_FILE"
    rm -f "$TEST_FILE"
    echo "READ_DELETE_TEST=PASS"
  else
    echo "WRITE_TEST=FAIL"
  fi
else
  echo "NFS_NOT_MOUNTED: write test skipped"
fi

echo
echo "===== FINAL MOUNT UNIT STATUS ====="
systemctl status mnt-pve-backup.mount --no-pager -l
```

| 確かめたこと | 結果 |
|---|---|
| systemd を通したマウント | `0` |
| つないだ先 | `192.168.0.254:/mnt/backup`（NFSv3・TCP） |
| `truenas-backup` | `active` |
| 書き込み・読み出し・削除 | すべて成功 |
| 待つサービス | 正常に終わった |

## 3.4　11月23日のバックアップの影響

> **実行先：pve**

```bash
echo "===== NFS MOUNT CONFIRMATION ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== POSTGRESQL BACKUP SCRIPT ====="
sed -n '1,260p' /usr/local/sbin/pg-logical-backup.sh

echo
echo "===== POSTGRESQL DAILY BACKUP DIRECTORIES ====="
find /mnt/pve/backup/postgresql/daily \
  -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>&1 | sort

echo
echo "===== NOVEMBER 23 POSTGRESQL BACKUP FILES ====="
if [ -d /mnt/pve/backup/postgresql/daily/2026-11-23 ]; then
  find /mnt/pve/backup/postgresql/daily/2026-11-23 \
    -maxdepth 2 -type f -printf '%P %s bytes\n' | sort
else
  echo "2026-11-23 DAILY DIRECTORY NOT FOUND"
fi

echo
echo "===== POSTGRESQL BACKUP MANIFESTS ====="
find /mnt/pve/backup/postgresql/daily/2026-11-23 \
  -maxdepth 2 -type f \( -iname '*sha256*' -o -iname '*manifest*' -o -iname '*metadata*' \) \
  -print 2>&1

echo
echo "===== LXC109 BACKUP ARCHIVES ====="
find /mnt/pve/backup/dump \
  -maxdepth 1 -type f -name 'vzdump-lxc-109-*' \
  -printf '%f %s bytes\n' 2>&1 | sort

echo
echo "===== LXC109 TEMPORARY FILES ====="
find /mnt/pve/backup/dump \
  -maxdepth 1 -name 'vzdump-lxc-109-*.tmp' \
  -printf '%f %s bytes\n' 2>&1

echo
echo "===== LATEST LXC109 BACKUP TASK LOG ====="
pvenode task log 'UPID:pve:0010D698:00B3FB4F:6B032DA9:vzdump:109:root@pam:' 2>&1 | tail -60

echo
echo "===== TRUE NAS BACKUP DATASET SNAPSHOTS ====="
zfs list -t snapshot -o name,creation \
  | grep '^backup@' | sort
```

```bash
BACKUP_DIR="/mnt/pve/backup/postgresql/daily/2026-11-23"

echo "===== VERIFY POSTGRESQL BACKUP CHECKSUMS ====="
cd "$BACKUP_DIR" && sha256sum -c SHA256SUMS
CHECKSUM_EXIT=$?
echo "CHECKSUM_EXIT=$CHECKSUM_EXIT"

echo
echo "===== COUNT DATABASE DUMP FILES ====="
find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.dump' | wc -l

echo
echo "===== CHECK BACKUP FILES FOR ZERO SIZE ====="
find "$BACKUP_DIR" -maxdepth 1 -type f -size 0 -printf '%f\n'

echo
echo "===== POSTGRESQL BACKUP SERVICE RESULT ====="
journalctl -u pg-logical-backup.service \
  --since "2026-11-23 00:00:00" \
  --until "2026-11-23 23:59:59" \
  --no-pager -o short-iso | tail -100
```

- PostgreSQL の11月23日の分は、17個のダンプと `SHA256SUMS` があり、チェックサムはすべて `OK`、0バイトのファイルも無い。02:01:03 に正常に終わっている
- LXC 109 の 03:00 のバックアップは失敗していた。一時スナップショットは消え、`.tmp` も残っていない。11月22日の成功したアーカイブは残っている

時刻を並べると、LXC 109 の失敗は 03:00、再起動は 06:50 です。**03:00 の失敗は、NFS のマウントの失敗では説明できません。**別の原因として調べます。

# 第4章　LXC 109 のバックアップが失敗した原因

## 4.1　前回の成功との違い

> **実行先：pve**

```bash
echo "===== NFS MOUNT OPTIONS ====="
findmnt -T /mnt/pve/backup -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== BACKUP DIRECTORY PERMISSIONS ====="
namei -l /mnt/pve/backup/dump

echo
echo "===== BACKUP DIRECTORY METADATA ====="
stat -c '%A %a %U:%G uid=%u gid=%g %n' \
  /mnt/pve/backup \
  /mnt/pve/backup/dump

echo
echo "===== ACL OF BACKUP DIRECTORIES ====="
if command -v getfacl >/dev/null 2>&1; then
  getfacl -p /mnt/pve/backup /mnt/pve/backup/dump
else
  echo "getfacl command not installed"
fi

echo
echo "===== PREVIOUS SUCCESSFUL LXC109 BACKUP LOG ====="
cat /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.log

echo
echo "===== FAILED LXC109 BACKUP LOG ====="
cat /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.log

echo
echo "===== LXC109 CONFIGURATION (READ ONLY) ====="
pct config 109 | grep -E '^(unprivileged|rootfs|mp[0-9]+|features):'

echo
echo "===== NFS EXPORT VISIBILITY ====="
showmount -e 192.168.0.254
```

ログでは、バックアップの `tar` が次のユーザー名前空間で動いていました。

```text
lxc-usernsexec
u:0:100000:65536
g:0:100000:65536
```

LXC 109 は非特権のコンテナ（`unprivileged: 1`）なので、コンテナの中の root はホストでは UID・GID `100000` になります。一方、NFS の `dump/` は第42部で次のようにしていました。

```text
drwx------ 700 root:root /mnt/pve/backup/dump
```

## 4.2　UID 100000 で書き込めるか

権限は変えずに、UID・GID `100000:100000` で一時ファイルを作れるかを試します。

> **実行先：pve**

```bash
echo "===== UID/GID 100000 WRITE ACCESS TEST ====="
TEST_FILE="/mnt/pve/backup/dump/.uid100000-write-test-$(date +%s)"

setpriv --reuid=100000 --regid=100000 --clear-groups \
  -- sh -c 'umask 077; printf "UID 100000 NFS permission test\n" > "$1"' \
  sh "$TEST_FILE"
WRITE_EXIT=$?

echo "UID100000_WRITE_EXIT=$WRITE_EXIT"

if [ "$WRITE_EXIT" -eq 0 ]; then
  echo "===== TEST FILE OWNER ====="
  stat -c '%A %a %U:%G uid=%u gid=%g %n' "$TEST_FILE"

  echo
  echo "===== REMOVE TEST FILE ====="
  rm -f "$TEST_FILE"
  echo "TEST_FILE_REMOVED=$?"
else
  echo "UID 100000 cannot create a file in the dump directory."
fi

echo
echo "===== DUMP DIRECTORY TIMESTAMPS ====="
stat -c 'birth=%w modify=%y change=%z access=%x %n' \
  /mnt/pve/backup/dump

echo
echo "===== NFS4 ACL TOOL AVAILABILITY ====="
if command -v nfs4_getfacl >/dev/null 2>&1; then
  nfs4_getfacl /mnt/pve/backup/dump
else
  echo "nfs4_getfacl is not installed"
fi

echo
echo "===== VERIFY EXISTING BACKUP ARCHIVE REMAINS ====="
stat -c '%A %a %U:%G %s bytes %n' \
  /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_22-20_28_42.tar.zst
```

`cannot create` になり、UID 100000 からは `dump/` に入れないことを確かめました。

## 4.3　TrueNAS の ACL と NFS の共有

TrueNAS CORE 12 では、ACL の取得は POST で呼び出します。読み取りだけで、ACL は変えません。

> **実行先：pve**

```bash
echo "===== TRUENAS ACL: BACKUP DATASET ROOT (POST) ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  -d '{"path":"/mnt/backup"}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  'https://192.168.0.254/api/v2.0/filesystem/getacl'

echo
echo "===== TRUENAS ACL: DUMP DIRECTORY (POST) ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -X POST \
  -H 'Content-Type: application/json' \
  -d '{"path":"/mnt/backup/dump"}' \
  -w '\nHTTP_STATUS=%{http_code}\n' \
  'https://192.168.0.254/api/v2.0/filesystem/getacl'
```

`/mnt/backup` も `/mnt/backup/dump` も `acltype: NFS4`、所有者は `0:0` でした。`dump` は owner@ 以外にディレクトリを通る権限（`EXECUTE`）がありません。

> **実行先：pve**

```bash
echo "===== FETCH TRUENAS NFS SHARES ====="
curl -k -sS \
  --connect-timeout 5 \
  --max-time 20 \
  --user root \
  -o /tmp/truenas-nfs-shares.json \
  -w 'HTTP_STATUS=%{http_code}\nCONTENT_TYPE=%{content_type}\n' \
  'https://192.168.0.254/api/v2.0/sharing/nfs'

echo
echo "===== PARSE NFS SHARE CONFIGURATION ====="
python3 - <<'PY'
import json
from pathlib import Path

p = Path("/tmp/truenas-nfs-shares.json")
try:
    data = json.loads(p.read_text())
    print("RESPONSE_TYPE:", type(data).__name__)
    if isinstance(data, list):
        print("SHARE_COUNT:", len(data))
        for item in data:
            if "/mnt/backup" in str(item.get("path", "")):
                print(json.dumps(item, indent=2, ensure_ascii=False))
    else:
        print(json.dumps(data, indent=2, ensure_ascii=False))
except Exception as e:
    print("JSON_PARSE_ERROR:", e)
    print(p.read_text(errors="replace")[:4000])
PY

echo
echo "===== VERIFY NFS EXPORT ====="
showmount -e 192.168.0.254

echo
echo "===== CURRENT DUMP DIRECTORY PERMISSIONS ====="
stat -c '%A %a %U:%G uid=%u gid=%g %n' /mnt/pve/backup/dump
```

```bash
echo "===== RAW TRUENAS NFS SHARE JSON ====="
python3 -m json.tool /tmp/truenas-nfs-shares.json

echo
echo "===== TOP-LEVEL KEYS AND PATH VALUES ====="
python3 - <<'PY'
import json
with open("/tmp/truenas-nfs-shares.json") as f:
    data = json.load(f)

for i, item in enumerate(data):
    print(f"ITEM {i}:")
    print("TYPE:", type(item).__name__)
    if isinstance(item, dict):
        print("KEYS:", list(item.keys()))
        for key, value in item.items():
            if "path" in key.lower() or "map" in key.lower() or "security" in key.lower():
                print(f"{key} = {value!r}")
PY
```

NFS の共有は `maproot_user = root`（クライアントの UID 0 だけをサーバーの root にする）、`mapall_user` は空でした。UID 100000 は root として扱われません。

## 4.4　失敗したときのログ

> **実行先：pve**

```bash
echo "===== FAILED LXC109 BACKUP LOG ====="
grep -R -n -C 8 \
  '2026_11_23-03_00_09\|Cannot open: Permission denied\|vzdump-lxc-109' \
  /var/log/vzdump \
  /var/log/pve \
  2>/dev/null | tail -180

echo
echo "===== LXC ARCHIVE CALLER ====="
grep -n -C 10 -E '->archive\(|archive\(\$task|tmptar|target\}' \
  /usr/share/perl5/PVE/VZDump.pm \
  /usr/share/perl5/PVE/VZDump/LXC.pm 2>/dev/null | head -220

echo
echo "===== VZDUMP ARCHIVE PIPELINE ====="
grep -n -C 8 -E 'compress|tmptar|rename|target.*tmp|file.*target' \
  /usr/share/perl5/PVE/VZDump.pm | tail -220
```

ログから、失敗していたのはアーカイブの書き込み先ではなく、`tar` が読み込む**一時ディレクトリ**だとわかりました。

```text
--directory=/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.tmp
...
tar: /mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-03_00_09.tmp: Cannot open: Permission denied
```

Proxmox は、非特権の LXC のファイルを読む `tar` を、UID・GID 100000 にした名前空間の中で動かします。一時ディレクトリは保存先の `dump/` の下に作られ、`dump/` が root だけの `0700` なので、UID 100000 はそこに届きません。一方、最終のアーカイブ（`.tar.dat`）はパイプの出力先で、ホストの root が開くので問題になりません。

したがって、TrueNAS の所有者・ACL・NFS の共有を変える必要はありません。**一時ディレクトリだけをローカルのディスクに置けば**よいことになります。

## 4.5　ジョブごとに一時ディレクトリを指定できるか

> **実行先：pve**

```bash
echo "===== TMPDIR PARAMETER DEFINITION ====="
sed -n '225,265p' /usr/share/perl5/PVE/VZDump/Common.pm

echo
echo "===== VZDUMP JOB API SCHEMA ====="
grep -R -n -C 5 -E 'tmpdir|job.*param|prune-backups|schedule' \
  /usr/share/perl5/PVE/API2/VZDump.pm \
  /usr/share/perl5/PVE/Jobs \
  2>/dev/null | head -240

echo
echo "===== LOCAL TMP DIRECTORY ====="
stat -c '%A %a %U:%G %n' /var/tmp
findmnt -T /var/tmp
df -h /var/tmp
```

`/var/tmp` は Proxmox のローカルの ext4 の上にあり、空きは約 66GB です。一時ディレクトリには主に LXC の設定のファイルが置かれるので、バックアップの本体の容量は要りません。

> **実行先：pve**

```bash
echo "===== BACKUP JOB UPDATE API ====="
sed -n '344,475p' /usr/share/perl5/PVE/API2/Backup.pm

echo
echo "===== JOB CONFIG PROPERTY INHERITANCE ====="
grep -n -A 45 -B 8 'sub json_config_properties' \
  /usr/share/perl5/PVE/VZDump/Common.pm

echo
echo "===== STORAGE CONFIGURATION ====="
cat /etc/pve/storage.cfg

echo
echo "===== CURRENT JOB DETAILS ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty
```

バックアップのジョブの更新の API（`update_job`）は、共通の設定（`json_config_properties()`）から `tmpdir` を取り込んでいて、**ジョブごとに `tmpdir` を指定できる**ことを確かめました。`/etc/vzdump.conf` の全体の設定にしなくても、`lxc109-daily` だけを変えられます。

# 第5章　ジョブの一時ディレクトリをローカルにする

## 5.1　変える内容

```text
対象ジョブ: lxc109-daily
変更項目: tmpdir
設定値: /var/tmp
```

## 5.2　設定する

変える前の `/etc/pve/jobs.cfg` を控え、設定し、API と設定ファイルの両方で反映を確かめます。バックアップは動かしません。

> **実行先：pve**

```bash
echo "===== BACKUP CURRENT JOB CONFIGURATION ====="
BACKUP_DIR="/root/lxc109-job-config-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

if cp -a /etc/pve/jobs.cfg "$BACKUP_DIR/jobs.cfg"; then
    sha256sum /etc/pve/jobs.cfg "$BACKUP_DIR/jobs.cfg"
    echo "CONFIG_BACKUP=$BACKUP_DIR/jobs.cfg"
else
    echo "ERROR: Configuration backup failed. No changes made."
fi

if [ -f "$BACKUP_DIR/jobs.cfg" ]; then
    echo
    echo "===== APPLY TMPDIR TO LXC109 JOB ONLY ====="
    pvesh set /cluster/backup/lxc109-daily --tmpdir /var/tmp
    UPDATE_EXIT=$?
    echo "UPDATE_EXIT=$UPDATE_EXIT"

    if [ "$UPDATE_EXIT" -eq 0 ]; then
        echo
        echo "===== VERIFY JOB THROUGH API ====="
        pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

        echo
        echo "===== VERIFY PERSISTED JOB CONFIG ====="
        grep -A 16 '^vzdump: lxc109-daily' /etc/pve/jobs.cfg
    fi
fi
```

- 変える前の `/etc/pve/jobs.cfg` を保存した（SHA256 が一致）
- API の応答に `"tmpdir": "/var/tmp"` がある
- `/etc/pve/jobs.cfg` に `tmpdir /var/tmp` が書かれた
- スケジュール・圧縮・保存先・世代・対象の CTID は変わっていない

## 5.3　名前空間から `/var/tmp` を読めるか

> **実行先：pve**

```bash
echo "===== LOCAL TMPDIR NAMESPACE ACCESS TEST ====="
TEST_DIR="$(mktemp -d /var/tmp/lxc109-tmpdir-check.XXXXXX)"
TEST_FILE="$TEST_DIR/metadata-test"

if [ -d "$TEST_DIR" ]; then
    chmod 755 "$TEST_DIR"
    printf 'LXC109 temporary metadata access test\n' > "$TEST_FILE"
    chmod 644 "$TEST_FILE"

    echo "--- Host permissions ---"
    stat -c '%A %a %U:%G %n' "$TEST_DIR" "$TEST_FILE"

    echo
    echo "--- Read test from LXC unprivileged user namespace ---"
    lxc-usernsexec \
      -m u:0:100000:65536 \
      -m g:0:100000:65536 \
      -- sh -c 'test -r "$1" && cat "$1"' sh "$TEST_FILE"
    TEST_EXIT=$?
    echo "NAMESPACE_READ_EXIT=$TEST_EXIT"

    rm -f "$TEST_FILE"
    rmdir "$TEST_DIR"
    echo "TEST_CLEANUP=completed"
else
    echo "ERROR: Could not create local test directory."
fi

echo
echo "===== VERIFY JOB SETTINGS AGAIN ====="
pvesh get /cluster/backup/lxc109-daily --output-format json-pretty

echo
echo "===== VERIFY NO BACKUP WAS STARTED BY THIS CHECK ====="
pgrep -af 'vzdump.*109' || echo "No matching vzdump process found."
```

非特権の LXC の名前空間から、`/var/tmp` の下の一時ディレクトリのファイルを読めました。テストのファイルは消え、バックアップの処理は動いていません。

いまのバックアップの構成は次のとおりです。

```text
対象: LXC 109 (PostgreSQL)
方式: snapshot
圧縮: zstd

一時ディレクトリ:
  /var/tmp              ← PVEローカル

最終保存先:
  /mnt/pve/backup/dump  ← TrueNAS NFS

スケジュール:
  毎日 03:00

世代管理:
  daily   7
  weekly  4
  monthly 3
```

## 5.4　バックアップをやり直す

定期のジョブと同じ保存先・方式で、一時ディレクトリに `/var/tmp` を指定して1回だけ実行し、そのあとアーカイブの圧縮の整合性も確かめます。いまある世代は消しません。

> **実行先：pve**

```bash
echo "===== PRE-BACKUP SAFETY CHECK ====="

if ! mountpoint -q /mnt/pve/backup; then
    echo "ERROR: TrueNAS backup mount is not mounted. Backup skipped."
else
    findmnt -T /mnt/pve/backup
    pvesm status --storage truenas-backup

    if pgrep -x vzdump >/dev/null 2>&1; then
        echo "ERROR: Another vzdump process is running. Backup skipped."
    else
        echo
        echo "===== START LXC109 BACKUP ====="
        START_TIME="$(date '+%Y-%m-%d %H:%M:%S')"
        START_EPOCH="$(date +%s)"

        vzdump 109 \
          --storage truenas-backup \
          --mode snapshot \
          --compress zstd \
          --tmpdir /var/tmp

        BACKUP_EXIT=$?
        echo "BACKUP_EXIT=$BACKUP_EXIT"

        echo
        echo "===== NEW ARCHIVE CHECK ====="
        ARCHIVE="$(find /mnt/pve/backup/dump \
          -maxdepth 1 -type f \
          -name 'vzdump-lxc-109-*.tar.zst' \
          -newermt "@$START_EPOCH" \
          -printf '%T@ %p\n' 2>/dev/null |
          sort -nr | head -1 | cut -d' ' -f2-)"

        if [ -n "$ARCHIVE" ]; then
            echo "ARCHIVE=$ARCHIVE"
            ls -lh "$ARCHIVE"

            echo
            echo "===== ZSTD INTEGRITY TEST ====="
            zstd -t "$ARCHIVE"
            echo "ZSTD_TEST_EXIT=$?"
        else
            echo "No new LXC109 archive found."
        fi

        echo
        echo "===== BACKUP LOGS ====="
        find /var/log/vzdump -maxdepth 1 -type f \
          -newermt "@$START_EPOCH" -printf '%TY-%Tm-%Td %TH:%TM:%TS %p\n' \
          2>/dev/null | sort
    fi
fi
```

| 項目 | 結果 |
|---|---|
| 実行の日時 | 2026-11-23 09:43:34 |
| 一時ディレクトリ | `/var/tmp` |
| かかった時間 | 20秒 |
| 終了コード | `0` |
| アーカイブ | `vzdump-lxc-109-2026_11_23-09_43_34.tar.zst`（約 473MiB） |
| zstd の整合性 | `ZSTD_TEST_EXIT=0` |

## 5.5　中身と後片付けを確かめる

> **実行先：pve**

```bash
ARCHIVE="/mnt/pve/backup/dump/vzdump-lxc-109-2026_11_23-09_43_34.tar.zst"
LOG="/var/log/vzdump/lxc-109.log"

echo "===== VERIFY ARCHIVE CONTENTS ====="
tar --use-compress-program=unzstd -tf "$ARCHIVE" | sed -n '1,30p'
TAR_LIST_EXIT=${PIPESTATUS[0]}
echo "TAR_LIST_EXIT=$TAR_LIST_EXIT"

echo
echo "===== VERIFY BACKUP LOG ====="
grep -nE '09:43:34|09:43:54|tmpdir|archive file size|Finished Backup|successfully' "$LOG" | tail -60

echo
echo "===== VERIFY TEMPORARY ARTIFACTS ====="
find /mnt/pve/backup/dump -maxdepth 1 \
  \( -name 'vzdump-lxc-109-2026_11_23-09_43_34.tmp' \
     -o -name 'vzdump-lxc-109-2026_11_23-09_43_34.tar.dat' \) \
  -print

echo
echo "===== VERIFY FINAL ARCHIVE ====="
stat -c 'FILE=%n SIZE=%s bytes MODE=%a OWNER=%U:%G' "$ARCHIVE"
```

| 確かめたこと | 結果 |
|---|---|
| tar の一覧 | `TAR_LIST_EXIT=0` |
| ログ | 正常に終わった |
| 一時ファイル | 残っていない |
| アーカイブ | `root:root`、495,748,185 バイト |

アーカイブの中に `./etc/vzdump/pct.conf`・`./etc/vzdump/pct.fw`、`./var/ossec/` の下の Wazuh 関係のデータ、PostgreSQL のコンテナのルートのファイルシステムがあることも確かめました。

# おわりに

第43部で、11月23日に見つかった2つのバックアップの問題を直しました。

| 項目 | 結果 |
|---|---|
| PostgreSQL の 02:00 のバックアップ | 成功（17個、チェックサム `OK`） |
| 再起動のあとの NFS | `truenas-nfs-ready.service` で TrueNAS の VM 100 の起動と NFSv3 の応答を待ってからマウントするようにした。マウントの試験は合格 |
| LXC 109 の 03:00 のバックアップ | 原因は、UID 100000 の `tar` が NFS の上の一時ディレクトリに届かないこと。ジョブに `tmpdir: /var/tmp` を設定し、やり直して成功 |
| TrueNAS の所有者・ACL・NFS の共有 | 変えていない |
| 別の課題 | `windows_d/windows_d` の VG のエラー、thin pool の容量の警告（設定は変えていない） |

次の第44部では、Proxmox がバックアップを正しく認識しているかを確かめ、復元したデータベースを本番と細かく比べます。
