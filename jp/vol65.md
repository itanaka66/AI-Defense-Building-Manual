---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第65部　別のホストでFSSを確かめる（VM 240）"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第65部です。第64部で、VM 230 の journal の FSS の封印を動かし、VM 230 の中で確かめました。VM 230 が乗っ取られたときにも信用できるように、**VM 230 とは別のホスト**で確かめます。

1. 封印した journal をひとまとめにして（切り替えてアーカイブにし）、Proxmox のホスト `pve` に移す
2. `pve` の systemd 252 ではこの形の journal を検証できないので、検証専用の VM 240（Ubuntu 24.04、systemd 255）を作る
3. `pve` から VM 240 に、journal と検証の鍵を移し、VM 240 で暗号の上で確かめる
4. 作った VM 230・保管した `pve`・確かめた VM 240 の3か所で、ファイルが変わっていないことを確かめる

検証の鍵の中身は表示しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）
  - **pve**：Proxmox のホスト（root）
  - **VM 240**：fss-verification（`192.168.0.222`、root。一般のユーザーでログインしたときは `sudo -i` で root になる）

# 第1章　封印した journal を `pve` に移す

## 1.1　検証用のアーカイブを作る

動いている journal をそのまま写すと、写している間にログが足されることがあります。journal を切り替えて、封印したアーカイブを作ります。ログの削除・サービスの再起動・鍵の変更はしません。

> **実行先：VM 230**

```bash
echo "===== VM230: APPROVED FSS VERIFICATION SNAPSHOT ROTATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Rotate journal ---"
journalctl --rotate
ROTATE_STATUS=$?
echo "ROTATE_EXIT_STATUS=$ROTATE_STATUS"

if [ "$ROTATE_STATUS" -ne 0 ]; then
    echo "ROTATION_FAILED=YES"
    exit "$ROTATE_STATUS"
fi

echo
echo "--- 2. Identify newest archived system journal ---"
ARCHIVE="$(find "$JDIR" -maxdepth 1 -type f \
  -name 'system@*.journal' -printf '%T@ %p\n' |
  sort -nr | head -n 1 | cut -d' ' -f2-)"

if [ -z "$ARCHIVE" ]; then
    echo "ARCHIVE_NOT_FOUND=YES"
    exit 1
fi

echo "ARCHIVE_PATH=$ARCHIVE"

echo
echo "--- 3. Verify archive FSS header ---"
journalctl --header --file="$ARCHIVE" |
  grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 4. Archive metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s MTIME=%y' "$ARCHIVE"

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_DELETION=NO"
echo "SERVICE_RESTARTED=NO"
```

アーカイブは `ARCHIVED`、`SEALED SEALED_CONTINUOUS`、`Tag objects` 9、8,388,608 バイトでした。

## 1.2　`pve` に移す

> **実行先：VM 230**

```bash
echo "===== VM230: TRANSFER FSS ARCHIVE TO PVE ====="

ARCHIVE="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal"
DEST="/root/fss-independent-system-20261124.journal"
SSH_KEY="/root/.ssh/id_ed25519_pve_fss"
KNOWN_HOSTS="/root/.ssh/known_hosts"

echo
echo "--- 1. Source archive preflight ---"
test -f "$ARCHIVE" || { echo "SOURCE_ARCHIVE_MISSING"; exit 1; }
stat -c 'SIZE=%s OWNER=%U:%G MODE=%a' "$ARCHIVE"

echo
echo "--- 2. Transfer archive to PVE ---"
scp -p \
  -i "$SSH_KEY" \
  -o BatchMode=yes \
  -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$KNOWN_HOSTS" \
  "$ARCHIVE" \
  "root@192.168.0.240:$DEST"
SCP_STATUS=$?
echo "SCP_EXIT_STATUS=$SCP_STATUS"

if [ "$SCP_STATUS" -ne 0 ]; then
    echo "TRANSFER_FAILED=YES"
    exit "$SCP_STATUS"
fi

echo
echo "--- 3. Compare source and destination SHA-256 ---"
LOCAL_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"
REMOTE_HASH="$(ssh \
  -i "$SSH_KEY" \
  -o BatchMode=yes \
  -o StrictHostKeyChecking=yes \
  -o UserKnownHostsFile="$KNOWN_HOSTS" \
  root@192.168.0.240 \
  "sha256sum '$DEST' | awk '{print \$1}'")"
SSH_STATUS=$?

echo "LOCAL_SHA256=$LOCAL_HASH"
echo "REMOTE_SHA256=$REMOTE_HASH"
echo "REMOTE_CHECK_EXIT_STATUS=$SSH_STATUS"

if [ "$SSH_STATUS" -eq 0 ] && [ "$LOCAL_HASH" = "$REMOTE_HASH" ]; then
    echo "TRANSFER_INTEGRITY=PASS"
else
    echo "TRANSFER_INTEGRITY=FAIL"
fi

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "SOURCE_JOURNAL_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
```

転送は成功し、VM 230 と `pve` で SHA-256 が一致しました。

## 1.3　`pve` では検証できない

`pve` の systemd は 252.39 で、このアーカイブのヘッダーを `SEALED ???` と表示し、検証は次のように止まりました。

```text
Cannot verify file with unknown extensions.
File corruption detected ... :000000
FAIL ... (Operation not supported)
```

VM 230 の systemd 255.4 では、同じアーカイブの検証は次のとおり成功します。

```text
PASS: ...system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal
=> Validated from Tue 2026-11-24 01:43:04 UTC to Tue 2026-11-24 02:00:00 UTC, final 0 entries not sealed.
VM230_ARCHIVE_VERIFY_EXIT_STATUS=0
```

journal の鍵が間違っているのでも、ファイルが壊れているのでもなく、systemd のバージョンの違いで、252 が新しい形を読めないためです。そこで、systemd 255 の検証専用の VM を作ります。

# 第2章　検証専用の VM 240 を作る

## 2.1　資源と ISO

設定は変えず、読み取りだけです。

> **実行先：pve**

```bash
echo "===== PVE: READ-ONLY RESOURCE AND VM INVENTORY ====="

echo
echo "--- 1. Host identity and system version ---"
hostname
pveversion
uname -r

echo
echo "--- 2. Host CPU and memory ---"
nproc
free -h
uptime

echo
echo "--- 3. Existing virtual machines ---"
qm list

echo
echo "--- 4. VM resource configuration (read-only) ---"
for VMID in $(qm list | awk 'NR > 1 {print $1}'); do
    echo
    echo "### VM $VMID"
    qm config "$VMID" |
      grep -E '^(name|memory|cores|sockets|cpu|numa|ostype|bios|machine|scsi[0-9]+|virtio[0-9]+|sata[0-9]+|ide[0-9]+|boot):'
done

echo
echo "--- 5. Proxmox storage status ---"
pvesm status

echo
echo "--- 6. LVM logical volumes ---"
lvs --units g -o lv_name,vg_name,lv_size,lv_attr,data_percent,metadata_percent

echo
echo "--- 7. Filesystem capacity ---"
df -hT

echo
echo "--- 8. Storage mount points ---"
findmnt -o TARGET,SOURCE,FSTYPE,OPTIONS / /var/lib/vz

echo
echo "READ_ONLY_INVENTORY=COMPLETED"
echo "VM_CONFIGURATION_MODIFIED=NO"
echo "STORAGE_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== PVE: READ-ONLY VERIFICATION VM PREREQUISITES ====="

echo
echo "--- 1. Available ISO images in local storage ---"
pvesm list local --content iso

echo
echo "--- 2. Available ISO images in ubuntu storage ---"
pvesm list ubuntu --content iso

echo
echo "--- 3. ISO files in local ISO directory ---"
if [ -d /var/lib/vz/template/iso ]; then
    ls -lh /var/lib/vz/template/iso/
else
    echo "LOCAL_ISO_DIRECTORY_NOT_FOUND"
fi

echo
echo "--- 4. Registered QEMU VM configuration IDs ---"
find /etc/pve/qemu-server -maxdepth 1 -type f \
  -name '*.conf' -printf '%f\n' | sort -V

echo
echo "--- 5. Proxmox suggested next VMID ---"
pvesh get /cluster/nextid

echo
echo "--- 6. Network bridge status (read-only) ---"
ip -brief address show vmbr0
ip -brief link show vmbr0

echo
echo "VM_CONFIGURATION_MODIFIED=NO"
echo "STORAGE_MODIFIED=NO"
echo "NETWORK_MODIFIED=NO"
```

CPU は64スレッド、メモリの空きは約101GiB、`local-lvm` の空きは約317GiB で、Ubuntu Server 24.04.5 の ISO がありました。VM 230 と同じ Ubuntu の世代・systemd 255 にするため、Ubuntu 24.04.5 を使います。

## 2.2　VMID 240 が空いているか

> **実行先：pve**

```bash
echo "===== PVE: VMID 240 COLLISION PREFLIGHT ====="

echo
echo "--- 1. QEMU VMID 240 ---"
if [ -f /etc/pve/qemu-server/240.conf ]; then
    echo "QEMU_VMID_240=IN_USE"
    qm config 240
else
    echo "QEMU_VMID_240=NOT_REGISTERED"
fi

echo
echo "--- 2. LXC CTID 240 ---"
if [ -f /etc/pve/lxc/240.conf ]; then
    echo "LXC_CTID_240=IN_USE"
    pct config 240
else
    echo "LXC_CTID_240=NOT_REGISTERED"
fi

echo
echo "--- 3. Existing VM and container list matches ---"
qm list | awk '$1 == 240'
pct list | awk '$1 == 240'

echo
echo "--- 4. Required storage status ---"
pvesm status --storage local-lvm
pvesm status --storage local

echo
echo "VMID_240_PREFLIGHT=COMPLETED"
echo "VM_CREATED=NO"
echo "STORAGE_MODIFIED=NO"
```

VMID 240 は、VM にも LXC にも使われていませんでした。

## 2.3　VM 240 を作る

| 項目 | 設定 |
|---|---|
| VMID・名前 | 240・`fss-verification` |
| OS | Ubuntu Server 24.04.5 |
| CPU・メモリ | 2 vCPU・4GiB |
| ディスク | 32GiB（`local-lvm`） |
| ネットワーク | `vmbr0` |

> **実行先：pve**

```bash
echo "===== PVE: CREATE FSS VERIFICATION VM 240 ====="

echo
echo "--- 1. Create VM 240 ---"
qm create 240 \
  --name fss-verification \
  --ostype l26 \
  --machine q35 \
  --cpu host \
  --cores 2 \
  --memory 4096 \
  --scsihw virtio-scsi-single \
  --scsi0 local-lvm:32,discard=on,iothread=1 \
  --ide2 local:iso/ubuntu-24.04.5-live-server-amd64.iso,media=cdrom \
  --boot 'order=scsi0;ide2' \
  --net0 virtio,bridge=vmbr0

CREATE_STATUS=$?
echo "VM_CREATE_EXIT_STATUS=$CREATE_STATUS"

if [ "$CREATE_STATUS" -ne 0 ]; then
    echo "VM_CREATE=FAILED"
    exit "$CREATE_STATUS"
fi

echo
echo "--- 2. Verify VM configuration ---"
qm config 240

echo
echo "--- 3. Verify VM registration ---"
qm list | awk 'NR == 1 || $1 == 240'

echo
echo "--- 4. Verify VM state ---"
qm status 240

echo
echo "VM_240_CREATE=COMPLETED"
echo "OS_INSTALLED=NO"
echo "VM_STARTED=NO"
echo "EXISTING_VMS_MODIFIED=NO"
```

作成のときに次の警告が出ます（thin pool の自動拡張の保護が無い・割り当ての合計が実際の容量を超えている。第41部で調べた状態と同じ）。

```text
You have not turned on protection against thin pools running out of space.
Sum of all thin volume sizes ... exceeds the size of thin pool ...
```

## 2.4　起動して OS を入れる

> **実行先：pve**

```bash
echo "===== PVE: START VM 240 UBUNTU INSTALLER ====="

echo
echo "--- 1. Confirm VM configuration ---"
qm config 240

echo
echo "--- 2. Start VM 240 ---"
qm start 240
START_STATUS=$?
echo "VM_START_EXIT_STATUS=$START_STATUS"

if [ "$START_STATUS" -ne 0 ]; then
    echo "VM_START=FAILED"
    exit "$START_STATUS"
fi

echo
echo "--- 3. Wait for VM state ---"
sleep 5
qm status 240

echo
echo "--- 4. Verify QEMU process ---"
qm list | awk 'NR == 1 || $1 == 240'

echo
echo "VM_240_STARTED=YES"
echo "OS_INSTALLATION=NOT_STARTED"
echo "EXISTING_VMS_MODIFIED=NO"
```

Proxmox の画面の **VM 240 → Console** で Ubuntu を入れます。構築の記録では、IP アドレス `192.168.0.222` で入れ、OpenSSH server を入れて受け付けるように設定しました。

## 2.5　入れたあとを確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: UBUNTU INSTALLATION VERIFICATION ====="

echo
echo "--- 1. Host identity ---"
hostname
id

echo
echo "--- 2. OS version ---"
cat /etc/os-release

echo
echo "--- 3. systemd and journalctl versions ---"
systemd --version | head -n 3
journalctl --version

echo
echo "--- 4. Network configuration ---"
ip -brief address
ip route

echo
echo "--- 5. SSH service status ---"
systemctl is-active ssh
systemctl is-enabled ssh

echo
echo "--- 6. Disk and filesystem ---"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
df -h /

echo
echo "--- 7. journal verification option ---"
journalctl --help | grep -E -- '--verify|--verify-key'

echo
echo "INSTALLATION_VERIFICATION=COMPLETED"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | VM 230 | VM 240 |
|---|---|---|
| Ubuntu | 24.04 | 24.04.5 LTS |
| systemd | 255.4 | 255.4 |
| FSS の検証のオプション | 対応 | 対応 |
| IP アドレス | `192.168.0.221` | `192.168.0.222` |

## 2.6　SSH を確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: SSH TRANSFER READINESS CHECK ====="

echo
echo "--- 1. SSH service status ---"
systemctl status ssh --no-pager -l
echo
systemctl is-active ssh
systemctl is-enabled ssh

echo
echo "--- 2. SSH listening sockets ---"
ss -lntp | grep -E '(:22[[:space:]]|:22$)' || true

echo
echo "--- 3. SSH host key fingerprints ---"
for KEY in /etc/ssh/ssh_host_*_key.pub; do
    [ -f "$KEY" ] && ssh-keygen -lf "$KEY"
done

echo
echo "--- 4. Transfer destination directory ---"
if [ -d /root ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a' /root
fi

echo
echo "--- 5. Existing target files ---"
for FILE in \
  /root/fss-independent-system-20261124.journal \
  /root/fss-verification-key-20261124.txt; do
    if [ -e "$FILE" ]; then
        stat -c 'EXISTS PATH=%n OWNER=%U:%G MODE=%a SIZE=%s' "$FILE"
    else
        echo "NOT_PRESENT: $FILE"
    fi
done

echo
echo "SSH_CONFIGURATION_MODIFIED=NO"
echo "FILES_MODIFIED=NO"
echo "SECRETS_DISPLAYED=NO"
```

SSH は `active (running)`、TCP 22 で待ち受け、root のホームは `root:root`・`700`、受け取るファイルはまだありません。ED25519 のホストの鍵のフィンガープリントを控えます。

# 第3章　VM 240 に移して確かめる

## 3.1　`pve` の側の確認

> **実行先：pve**

```bash
echo "===== PVE: VM240 TRANSFER SOURCE AND HOST IDENTITY PREFLIGHT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify source files ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY"

echo
echo "--- 2. Verify source journal hash ---"
sha256sum "$JOURNAL"

echo
echo "--- 3. Verify source key hash (hash only; never display key) ---"
sha256sum "$KEY"

echo
echo "--- 4. Retrieve VM240 ED25519 host key ---"
SCAN="$(ssh-keyscan -t ed25519 192.168.0.222 2>/dev/null)"
if [ -z "$SCAN" ]; then
    echo "HOST_KEY_SCAN=FAILED"
    exit 1
fi

printf '%s\n' "$SCAN" | ssh-keygen -lf -
ACTUAL="$(printf '%s\n' "$SCAN" | ssh-keygen -lf - | awk '{print $2}')"
EXPECTED="SHA256:EgIQy0eg6otMhyALG3QvpE5YbGslDJllQZSwi/KWxHw"

if [ "$ACTUAL" = "$EXPECTED" ]; then
    echo "VM240_HOST_KEY_MATCH=PASS"
else
    echo "VM240_HOST_KEY_MATCH=FAIL"
    exit 1
fi

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "REMOTE_FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

転送の元の2つのファイル（journal・検証の鍵）があり、journal の SHA-256 は前の転送のときと同じでした。VM 240 のホストの鍵も、控えたフィンガープリントと一致しました。

## 3.2　移す

照らし合わせたホストの鍵を使って、VM 240 のユーザー `ag` の `/home/ag/` に移します。パスワードを聞かれたら、VM 240 の `ag` のパスワードを入力します（チャットやメモには書きません）。

> **実行先：pve**

```bash
echo "===== PVE: TRANSFER FSS VERIFICATION MATERIAL TO VM240 ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"
KNOWN="/root/.ssh/known_hosts_vm240_fss_20261124"
EXPECTED="SHA256:EgIQy0eg6otMhyALG3QvpE5YbGslDJllQZSwi/KWxHw"

echo
echo "--- 1. Pin verified VM240 host key ---"
SCAN="$(ssh-keyscan -t ed25519 192.168.0.222 2>/dev/null)"
ACTUAL="$(printf '%s\n' "$SCAN" | ssh-keygen -lf - | awk '{print $2}')"

if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "HOST_KEY_MATCH=FAIL"
    exit 1
fi

printf '%s\n' "$SCAN" > "$KNOWN"
chmod 600 "$KNOWN"
echo "HOST_KEY_MATCH=PASS"

echo
echo "--- 2. Transfer journal archive ---"
scp -o UserKnownHostsFile="$KNOWN" \
    -o StrictHostKeyChecking=yes \
    "$JOURNAL" ag@192.168.0.222:/home/ag/
JOURNAL_STATUS=$?
echo "JOURNAL_TRANSFER_STATUS=$JOURNAL_STATUS"

if [ "$JOURNAL_STATUS" -ne 0 ]; then
    echo "TRANSFER=FAILED"
    exit "$JOURNAL_STATUS"
fi

echo
echo "--- 3. Transfer FSS verification key ---"
scp -o UserKnownHostsFile="$KNOWN" \
    -o StrictHostKeyChecking=yes \
    "$KEY" ag@192.168.0.222:/home/ag/
KEY_STATUS=$?
echo "KEY_TRANSFER_STATUS=$KEY_STATUS"

if [ "$KEY_STATUS" -ne 0 ]; then
    echo "TRANSFER=PARTIAL"
    exit "$KEY_STATUS"
fi

echo
echo "TRANSFER=COMPLETED"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "SOURCE_FILES_MODIFIED=NO"
```

2つのファイルとも終了コード `0` で移りました。

## 3.3　VM 240 で一致を確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: VERIFY TRANSFERRED FSS MATERIAL ====="

JOURNAL="/home/ag/fss-independent-system-20261124.journal"
KEY="/home/ag/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify transferred files ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY" || exit 1

echo
echo "--- 2. Verify journal SHA256 ---"
JOURNAL_HASH="$(sha256sum "$JOURNAL" | awk '{print $1}')"
echo "JOURNAL_SHA256=$JOURNAL_HASH"
if [ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ]; then
    echo "JOURNAL_HASH_MATCH=PASS"
else
    echo "JOURNAL_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 3. Verify key SHA256 (content not displayed) ---"
KEY_HASH="$(sha256sum "$KEY" | awk '{print $1}')"
echo "KEY_SHA256=$KEY_HASH"
if [ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ]; then
    echo "KEY_HASH_MATCH=PASS"
else
    echo "KEY_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "TRANSFERRED_FILES_INTEGRITY=PASS"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "FILES_MOVED_OR_MODIFIED=NO"
```

journal・検証の鍵とも、`pve` の元のファイルと SHA-256 が一致しました（journal 8MiB、鍵44バイト）。

## 3.4　root 専用の場所に置く

> **実行先：VM 240**

```bash
echo "===== VM240: INSTALL FSS VERIFICATION MATERIAL ====="

SRC_JOURNAL="/home/ag/fss-independent-system-20261124.journal"
SRC_KEY="/home/ag/fss-verification-key-20261124.txt"
DST_JOURNAL="/root/fss-independent-system-20261124.journal"
DST_KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Check destination paths ---"
for f in "$DST_JOURNAL" "$DST_KEY"; do
    if [ -e "$f" ]; then
        echo "DESTINATION_ALREADY_EXISTS=$f"
        exit 1
    fi
done

echo
echo "--- 2. Copy verified files into root-only area ---"
install -o root -g root -m 600 "$SRC_JOURNAL" "$DST_JOURNAL" || exit 1
install -o root -g root -m 600 "$SRC_KEY" "$DST_KEY" || exit 1

echo
echo "--- 3. Verify installed file hashes ---"
sha256sum "$DST_JOURNAL" "$DST_KEY"

JOURNAL_HASH="$(sha256sum "$DST_JOURNAL" | awk '{print $1}')"
KEY_HASH="$(sha256sum "$DST_KEY" | awk '{print $1}')"

[ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ] || exit 1
[ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ] || exit 1

echo
echo "--- 4. Verify ownership and permissions ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$DST_JOURNAL" "$DST_KEY"

echo
echo "ROOT_COPY_HASH_MATCH=PASS"
echo "ROOT_COPY_PERMISSIONS=SET"
echo "SOURCE_FILES_PRESERVED=YES"
echo "KEY_CONTENT_DISPLAYED=NO"
```

journal・検証の鍵とも `root:root`・`600` で `/root/` に置き、ハッシュは一致しました。`/home/ag/` の元のファイルは残しています。

## 3.5　VM 240 で確かめる

> **実行先：VM 240**

```bash
echo "===== VM240: INDEPENDENT FSS ARCHIVE VERIFICATION ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify systemd version ---"
systemd --version | head -n 1

echo
echo "--- 2. Inspect archived journal header ---"
journalctl --header --file="$JOURNAL" | grep -E '^(File path|State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 3. Verify FSS authenticity ---"
journalctl --verify \
    --verify-key="$(cat "$KEY")" \
    --file="$JOURNAL"
VERIFY_STATUS=$?

echo
echo "VM240_FSS_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "VM240_INDEPENDENT_FSS_VERIFICATION=PASS"
else
    echo "VM240_INDEPENDENT_FSS_VERIFICATION=FAIL"
fi

echo "KEY_CONTENT_DISPLAYED=NO"
echo "ARCHIVE_MODIFIED=NO"
exit "$VERIFY_STATUS"
```

| 確かめたこと | 結果 |
|---|---|
| 確かめたホスト | VM 240 `192.168.0.222`（systemd 255.4） |
| アーカイブ | `ARCHIVED`、`SEALED`・`SEALED_CONTINUOUS`、`Tag objects` 9 |
| 確かめた期間 | 2026-11-24 01:43:04〜02:00:00 UTC |
| `journalctl --verify --verify-key` | `PASS` |

**VM 230 とは別のホストで、VM 230 から移したアーカイブの FSS の検証に成功しました。**

# 第4章　3か所の最後の点検

## 4.1　VM 240

> **実行先：VM 240**

```bash
echo "===== VM240: FINAL READ-ONLY FSS AUDIT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Verification material metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY"

echo
echo "--- 3. SHA256 integrity ---"
sha256sum "$JOURNAL" "$KEY"

echo
echo "--- 4. Archive FSS header ---"
journalctl --header --file="$JOURNAL" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 5. Repeat cryptographic verification ---"
journalctl --verify \
    --verify-key="$(cat "$KEY")" \
    --file="$JOURNAL"
VERIFY_STATUS=$?

echo
echo "FINAL_AUDIT_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "FINAL_AUDIT_RESULT=PASS"
else
    echo "FINAL_AUDIT_RESULT=FAIL"
fi

echo
echo "FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"

exit "$VERIFY_STATUS"
```

最初の検証と同じく、もう一度確かめても FSS の検証は合格で、ハッシュ・所有者・権限も変わっていませんでした。

## 4.2　`pve`

> **実行先：pve**

```bash
echo "===== PVE: FINAL FSS SOURCE PRESERVATION AUDIT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Source file metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY" || exit 1

echo
echo "--- 3. Source SHA256 integrity ---"
JOURNAL_HASH="$(sha256sum "$JOURNAL" | awk '{print $1}')"
KEY_HASH="$(sha256sum "$KEY" | awk '{print $1}')"

echo "JOURNAL_SHA256=$JOURNAL_HASH"
echo "KEY_SHA256=$KEY_HASH"

if [ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ] &&
   [ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ]; then
    echo "PVE_SOURCE_HASH_MATCH=PASS"
else
    echo "PVE_SOURCE_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 4. Archive header compatibility ---"
journalctl --header --file="$JOURNAL" 2>&1 |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):|unknown extensions|corruption detected'

echo
echo "PVE_SOURCE_FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
```

journal の原本・検証の鍵の SHA-256 は一致し、所有者・権限も変わっていませんでした（`pve` の systemd 252 では暗号の上の検証はできません）。

## 4.3　VM 230

> **実行先：VM 230**

```bash
echo "===== VM230: FINAL FSS ORIGIN AUDIT ====="

KEY="/root/fss-verification-key-20261124.txt"
ARCHIVE="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal"
CURRENT="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Verify source archive and key metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$ARCHIVE" "$KEY" || exit 1

echo
echo "--- 3. Verify source archive SHA256 ---"
sha256sum "$ARCHIVE"
ARCHIVE_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"

if [ "$ARCHIVE_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ]; then
    echo "VM230_ARCHIVE_HASH_MATCH=PASS"
else
    echo "VM230_ARCHIVE_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 4. Inspect archived journal FSS header ---"
journalctl --header --file="$ARCHIVE" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 5. Re-verify archived journal cryptographically ---"
journalctl --verify --verify-key="$(cat "$KEY")" --file="$ARCHIVE"
ARCHIVE_STATUS=$?
echo "VM230_ARCHIVE_VERIFY_EXIT_STATUS=$ARCHIVE_STATUS"

echo
echo "--- 6. Inspect current system journal FSS header ---"
journalctl --header --file="$CURRENT" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"

exit "$ARCHIVE_STATUS"
```

| 場所 | 役割 | 結果 |
|---|---|---|
| VM 230 | 作った元 | SHA-256 一致、`SEALED`・`SEALED_CONTINUOUS`、`Tag objects` 9、検証は終了コード `0` |
| `pve` | 保管 | journal・鍵の SHA-256 一致、原本は変わっていない |
| VM 240 | 別のホストでの検証 | systemd 255.4 で検証に合格 |

# おわりに

第65部で、FSS で封印した VM 230 の journal を、別のホスト（VM 240）で確かめました。

| 項目 | 結果 |
|---|---|
| 検証用のアーカイブ | VM 230 → `pve` → VM 240、すべての場所で SHA-256 一致 |
| `pve` | systemd 252 のため、この形の journal を検証できない（保管だけ） |
| VM 240 | Ubuntu 24.04.5・systemd 255.4、2 vCPU・4GiB・32GiB、`192.168.0.222` |
| 別のホストでの検証 | 合格 |

次の第66部では、この検証を15分ごとに自動で行うようにします。
