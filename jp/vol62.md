---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第62部　ログの改ざんに備えるFSSの鍵を作る"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第62部です。第61部で、journal の容量の上限を設定しました。ここでは、ログを読める人の範囲を最後に点検したうえで、**ログが書き換えられたことを見つけるための仕組み**を用意します。

systemd の journal には **FSS（Forward Secure Sealing）** という仕組みがあります。

- 秘密の側の封印の鍵（Seal 鍵）は VM の中に置き、一定の時間ごと（ここでは15分）に journal を封印する。鍵は時間とともに先へ進み、前の時間の鍵は残らない
- 検証の鍵は VM の外に保管し、`journalctl --verify --verify-key=…` で、封印したあとに書き換えられていないかを確かめる

設定の `Seal=yes`（既定）だけでは FSS は動かず、`journalctl --setup-keys` で鍵を作る必要があります。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

> **注意：** 検証の鍵の中身は、画面に出したり、貼り付けたりしないでください。

# 第1章　ログを読める人の最後の点検

## 1.1　syslog

> **実行先：VM 230**

```bash
echo "===== VM230: LOG ACCESS CONTROL FINAL AUDIT ====="

echo
echo "--- 1. Log directory permissions ---"
namei -l /var/log/syslog
namei -l /var/log/auth.log

echo
echo "--- 2. Log directory ACL ---"
getfacl -cp /var/log 2>/dev/null
getfacl -cp /var/log/syslog /var/log/auth.log 2>/dev/null

echo
echo "--- 3. Log file permissions ---"
stat -c '%A %a %U:%G %n' \
  /var/log \
  /var/log/syslog \
  /var/log/auth.log \
  /var/log/syslog.1 \
  /var/log/auth.log.1

echo
echo "--- 4. Relevant group membership ---"
getent group adm
getent group syslog
id ai-defense
id aidefense
id syslog

echo
echo "--- 5. Rsyslog spool permissions ---"
namei -l /var/spool/rsyslog
stat -c '%A %a %U:%G %n' /var/spool/rsyslog

echo
echo "--- 6. Log access-related capabilities ---"
getcap -r /usr/sbin/rsyslogd /usr/bin/journalctl 2>/dev/null || true

echo
echo "LOG_FILES_MODIFIED=NO"
echo "ACL_MODIFIED=NO"
echo "PERMISSIONS_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

`/var/log/syslog`・`/var/log/auth.log`・切り替えたログは `syslog:adm`・`640` で、追加の ACL はなく、サービスのアカウント `ai-defense` にログを読む権限は付いていませんでした。

## 1.2　journal

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL ACCESS CONTROL AUDIT ====="

echo
echo "--- 1. Journal-related group membership ---"
getent group systemd-journal
getent group adm
id ai-defense
id aidefense
id syslog

echo
echo "--- 2. Persistent journal directory ---"
if [ -d /var/log/journal ]; then
  namei -l /var/log/journal
  stat -c '%A %a %U:%G %n' /var/log/journal
else
  echo "PERSISTENT_JOURNAL_DIRECTORY=ABSENT"
fi

echo
echo "--- 3. Runtime journal directory ---"
if [ -d /run/log/journal ]; then
  namei -l /run/log/journal
  stat -c '%A %a %U:%G %n' /run/log/journal
else
  echo "RUNTIME_JOURNAL_DIRECTORY=ABSENT"
fi

echo
echo "--- 4. Journal file ownership and permissions ---"
find /var/log/journal /run/log/journal \
  -type f \( -name '*.journal' -o -name '*.journal~' \) \
  -exec stat -c '%A %a %U:%G %s %n' {} + \
  2>/dev/null | head -60

echo
echo "--- 5. Journal directory ACL ---"
getfacl -cp /var/log/journal /run/log/journal \
  2>/dev/null || true

echo
echo "--- 6. Journal access policy ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|ReadKMsg|Seal|ForwardToSyslog)=' || true

echo
echo "JOURNAL_FILES_MODIFIED=NO"
echo "ACL_MODIFIED=NO"
echo "PERMISSIONS_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 項目 | 結果 |
|---|---|
| `/var/log/journal`・`/run/log/journal` | `root:systemd-journal`・`2755` |
| journal のファイル | `root:systemd-journal`・`640` |
| `systemd-journal` のグループ | メンバーなし |
| `ai-defense` | journal を読むグループに入っていない |

権限の変更は要りません。

## 1.3　整合性と永続の保存

> **実行先：VM 230**

```bash
echo "===== VM230: LOG INTEGRITY AND PERSISTENCE AUDIT ====="

echo
echo "--- 1. Journald sealing configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Seal|Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize)=' || true

echo
echo "--- 2. Journal verification ---"
journalctl --verify --no-pager 2>&1 | tail -35

echo
echo "--- 3. Log file immutable attributes ---"
lsattr \
  /var/log/syslog \
  /var/log/auth.log \
  /var/log/journal 2>&1

echo
echo "--- 4. Filesystem mount options ---"
findmnt -T /var/log -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "--- 5. Log filesystem capacity ---"
df -h /var/log
df -i /var/log

echo
echo "--- 6. Rsyslog output destinations ---"
grep -RInE '^[[:space:]]*[^#].*(/var/log/|@@?[^[:space:]]+)' \
  /etc/rsyslog.conf /etc/rsyslog.d \
  2>/dev/null || true

echo
echo "--- 7. Journal file count and size ---"
find /var/log/journal -type f \
  \( -name '*.journal' -o -name '*.journal~' \) \
  -printf '%s %p\n' 2>/dev/null |
  awk '{count++; total+=$1} END {
    printf "FILE_COUNT=%d\nTOTAL_BYTES=%d\nTOTAL_MiB=%.2f\n",
    count, total, total/1048576
  }'

echo
echo "JOURNAL_FILES_MODIFIED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

容量の上限（512MB・空き2GB・ファイル64MB）、表示されたファイルの検査はすべて合格、immutable の属性なし、`/var/log` は ext4 で読み書きのマウントでした。

# 第2章　FSS に対応しているか

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL FSS CAPABILITY AND KEY AUDIT ====="

echo
echo "--- 1. Systemd version ---"
systemd --version | head -3

echo
echo "--- 2. Installed journald.conf documentation ---"
if command -v col >/dev/null 2>&1; then
  MANPAGER=cat man journald.conf 2>/dev/null |
    col -b |
    grep -A12 -B4 -E '^[[:space:]]*Seal=|Forward Secure Sealing'
else
  echo "col command unavailable; checking compressed manual"
  zcat /usr/share/man/man5/journald.conf.5.gz 2>/dev/null |
    grep -A12 -B4 -E 'Seal=|Forward Secure Sealing' |
    head -60
fi

echo
echo "--- 3. Seal configuration in all journald config files ---"
grep -RInE '^[[:space:]]*Seal[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  /usr/lib/systemd/journald.conf.d \
  /lib/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 4. Existing FSS-related file metadata ---"
find /var/log /var/lib/systemd /etc/systemd \
  -maxdepth 4 -type f \
  \( -iname '*seal*' -o -iname '*fss*' -o -iname '*journal*key*' \) \
  -printf '%M %u:%g %s %p\n' 2>/dev/null |
  head -60

echo
echo "--- 5. Journal header metadata ---"
journalctl --header --no-pager 2>&1 | head -60

echo
echo "--- 6. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEYS_DISPLAYED=NO"
echo "KEY_CONTENT_READ=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
```

| 項目 | 判定 |
|---|---|
| systemd の FSS への対応 | 対応している（systemd 255） |
| Seal の既定 | 有効 |
| Seal の明示の設定 | なし |
| FSS の鍵のファイル | 見つからない |
| journal のヘッダーの `Tag objects` | 0 |
| FSS が動いているか | 動いていない |

journal の整合性の検査が合格でも、FSS による改ざんの検出とは別のものです。次の順で進めます。

1. FSS の鍵を作る
2. 検証の鍵を VM 230 とは別の安全な場所に保管する（第63部）
3. 秘密の鍵の権限と場所を確かめる
4. 新しくできる journal が封印されることを確かめる（第64部）
5. `journalctl --verify --verify-key=...` で確かめる手順を作る

すでにある journal に、さかのぼって FSS の保護が付くわけではありません。

# 第3章　FSS の鍵を作る

## 3.1　鍵を作る

標準の15分の間隔で鍵を作ります。検証の鍵は、VM 230 の root 専用のファイルに一時的に保存し、画面には出しません。journald は再起動しません。

> **実行先：VM 230**

```bash
echo "===== VM230: GENERATE JOURNAL FSS KEY PAIR ====="

VERIFY_FILE="/root/fss-verification-key-20261124.txt"
ERROR_FILE="/root/fss-setup-diagnostics-20261124.txt"

echo
echo "--- 1. Pre-generation checks ---"

if [ -e "$VERIFY_FILE" ] || [ -e "$ERROR_FILE" ]; then
  echo "ABORT=TARGET_FILE_ALREADY_EXISTS"
  exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "ABORT=ROOT_REQUIRED"
  exit 1
fi

umask 077

echo "RUN_AS=root"
echo "INTERVAL=15min"
echo "FORCE_OVERWRITE=NO"

echo
echo "--- 2. Generate FSS keys ---"

journalctl --setup-keys --interval=15min \
  > "$VERIFY_FILE" 2> "$ERROR_FILE"
SETUP_STATUS=$?

chmod 600 "$VERIFY_FILE" "$ERROR_FILE"
chown root:root "$VERIFY_FILE" "$ERROR_FILE"

echo "SETUP_EXIT_STATUS=$SETUP_STATUS"

echo
echo "--- 3. Verification key file metadata (content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$VERIFY_FILE"

echo
echo "--- 4. Diagnostic file metadata (content hidden) ---"
stat -c '%A %a %U:%G %s bytes %n' "$ERROR_FILE"

echo
echo "--- 5. FSS-related journal file metadata ---"
find /var/log/journal -maxdepth 3 -type f \
  \( -iname '*fss*' -o -iname '*seal*' \) \
  -exec stat -c '%A %a %U:%G %s bytes %n' {} + \
  2>/dev/null || true

echo
echo "--- 6. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "VERIFICATION_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_DELETED=NO"
echo "JOURNAL_VACUUM_EXECUTED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 確かめたこと | 結果 |
|---|---|
| 終了コード | `0` |
| 秘密の側の FSS のファイル | `/var/log/journal/…/fss`、`root:systemd-journal`・`600` |
| 検証の鍵のファイル | `/root/fss-verification-key-20261124.txt`、`root:root`・`600` |
| journald | 動いたまま、再起動なし |

## 3.2　鍵の形を確かめる

> **実行先：VM 230**

```bash
echo "===== VM230: FSS KEY GENERATION VERIFICATION ====="

echo
echo "--- 1. Verification key format (content hidden) ---"
python3 - <<'PY'
from pathlib import Path
import base64

p = Path("/root/fss-verification-key-20261124.txt")
data = p.read_bytes()

try:
    text = data.decode("ascii").strip()
    decoded = base64.b64decode(text, validate=True)
    valid = (
        len(data) == 44
        and len(text) == 43
        and len(decoded) == 32
    )
except Exception:
    valid = False

print("VERIFICATION_KEY_FORMAT=" + ("PASS" if valid else "FAIL"))
print("KEY_CONTENT_DISPLAYED=NO")
PY

echo
echo "--- 2. Sanitized setup diagnostics ---"
sed -E 's/[A-Za-z0-9+\/=_-]{24,}/[REDACTED]/g' \
  /root/fss-setup-diagnostics-20261124.txt

echo
echo "--- 3. FSS secret file metadata ---"
stat -c '%A %a %U:%G %s bytes %n' \
  /var/log/journal/*/fss

echo
echo "--- 4. Journal header sealing indicators ---"
journalctl --header --no-pager 2>/dev/null |
  grep -E '^(File path:|State:|Tag objects:)' |
  head -45

echo
echo "--- 5. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "FSS_SECRET_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

このスクリプトの形の検査は「43文字の標準の Base64」を前提にしていて、systemd が実際に出す形と合わず、`FAIL` になりました。検査のしかたを変えて確かめ直します。

> **実行先：VM 230**

```bash
echo "===== VM230: FSS VERIFICATION KEY FORMAT RECHECK ====="

python3 - <<'PY'
from pathlib import Path
import base64
import re

p = Path("/root/fss-verification-key-20261124.txt")
data = p.read_bytes()

print("FILE_SIZE=", len(data))
print("ASCII_ONLY=", all(b < 128 for b in data))
print("TRAILING_NEWLINE=", data.endswith(b"\n"))

try:
    value = data.decode("ascii").strip()
    print("CHARACTER_COUNT=", len(value))
    print("BASE64URL_CHARSET=",
          bool(re.fullmatch(r"[A-Za-z0-9_-]+", value)))

    padded = value + "=" * ((4 - len(value) % 4) % 4)
    decoded = base64.urlsafe_b64decode(padded)

    print("DECODED_LENGTH=", len(decoded))
    print("BASE64URL_FORMAT=",
          "PASS" if len(decoded) == 32 else "FAIL")
except Exception:
    print("BASE64URL_FORMAT=FAIL")

print("KEY_CONTENT_DISPLAYED=NO")
PY

echo
echo "--- FSS secret file metadata ---"
stat -c '%A %a %U:%G %s %n' /var/log/journal/*/fss

echo
echo "--- Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "KEY_REGENERATED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "SERVICE_RESTARTED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
```

32バイトに正しくデコードでき、検証の鍵の形は正常でした（ファイルは44バイト、ASCII だけ、最後に改行）。

# おわりに

第62部で、ログを読める人の範囲を確かめ、FSS の鍵を作りました。

| 項目 | 結果 |
|---|---|
| ログの権限 | syslog・journal とも、サービスのアカウントは読めない |
| FSS への対応 | systemd 255 で対応、`Seal` は既定で有効 |
| FSS の鍵 | 15分の間隔で作った。秘密の側は VM 230 の journal のディレクトリ（`600`）、検証の鍵は `/root/fss-verification-key-20261124.txt`（`600`） |
| まだのこと | 検証の鍵を VM の外に保管する、封印が始まることを確かめる |

検証の鍵の保管先は、**Proxmox のホスト `pve` の root 専用の場所**に決めました。次の第63部で、VM 230 から安全に移します。
