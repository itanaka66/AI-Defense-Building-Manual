---
title: "AI自律型サイバー防御システム 構築マニュアル 第3巻"
subtitle: "第61部　ログの秘密の点検とjournalの容量の上限"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第3巻の第61部です。第60部で、API のエラーの応答とログの権限を点検しました。ここでは次のことを行います。

1. syslog・journal に、トークンのような文字列が残っていないかを、数だけで調べる
2. journal の保存の期間と増え方を調べ、容量の上限を決めて設定する
3. journald を再起動して設定を反映し、journal の整合性を確かめる
4. journald・rsyslog・logrotate のログの管理の全体を点検する

ログの本文は表示しません。既存のログは消しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

# 第1章　ログに秘密が残っていないか

## 1.1　いまの syslog・auth.log

一致した数だけを数えます。

> **実行先：VM 230**

```bash
echo "===== VM230: SECRET DISCLOSURE LOG AUDIT ====="

echo
echo "--- 1. Token-like patterns (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Eic \
    'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
    "$f" 2>/dev/null || true
done

echo
echo "--- 2. Known test marker check (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true
done

echo
echo "--- 3. AI Defense application log entries (counts only) ---"
for f in /var/log/syslog /var/log/auth.log; do
  [ -f "$f" ] || continue
  printf '%s: ' "$f"
  grep -Eic 'ai-defense-manager|uvicorn|fastapi' "$f" 2>/dev/null || true
done

echo
echo "LOG_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

トークンの形・秘密の情報の形の一致は **0件**、試験に使った文字列 `VALIDATION_SECRET_MARKER` も0件でした。AI Defense に関係するログは syslog に14,184件、auth.log に830件ありますが、秘密の情報が入っているという意味ではありません。

## 1.2　切り替えたあとのログ

> **実行先：VM 230**

```bash
echo "===== VM230: ROTATED LOG SECRET DISCLOSURE AUDIT ====="

echo
echo "--- 1. Current and rotated log files ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%f\n' | sort

echo
echo "--- 2. Token-like pattern counts ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) -print0 |
while IFS= read -r -d '' f; do
  case "$f" in
    *.gz) count=$(zgrep -Eic \
      'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
      "$f" 2>/dev/null || true) ;;
    *) count=$(grep -Eic \
      'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
      "$f" 2>/dev/null || true) ;;
  esac
  printf '%s: %s\n' "$(basename "$f")" "${count:-0}"
done

echo
echo "--- 3. Known test marker counts ---"

find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) -print0 |
while IFS= read -r -d '' f; do
  case "$f" in
    *.gz) count=$(zgrep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true) ;;
    *) count=$(grep -Fic 'VALIDATION_SECRET_MARKER' "$f" 2>/dev/null || true) ;;
  esac
  printf '%s: %s\n' "$(basename "$f")" "${count:-0}"
done

echo
echo "LOG_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 対象 | トークンの形 | 試験の文字列 |
|---|---:|---:|
| syslog | 0 | 0 |
| syslog.1 | 0 | 0 |
| auth.log | 0 | 0 |
| auth.log.1 | 0 | 0 |

## 1.3　journal

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL SECRET AND RETENTION AUDIT ====="

echo
echo "--- 1. Journald token-like pattern count ---"
journalctl --no-pager -o cat 2>/dev/null |
  grep -Eic \
  'Bearer[[:space:]]+[A-Za-z0-9._~+/-]{16,}|(api[_-]?key|access[_-]?token|refresh[_-]?token|secret)[[:space:]=:]+[^[:space:]]{12,}' \
  || true

echo
echo "--- 2. Known test marker count ---"
journalctl --no-pager -o cat 2>/dev/null |
  grep -Fic 'VALIDATION_SECRET_MARKER' || true

echo
echo "--- 3. Journald disk usage ---"
journalctl --disk-usage

echo
echo "--- 4. Effective journald storage limits ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|RuntimeMaxUse|RuntimeKeepFree|RuntimeMaxFileSize|RuntimeMaxFiles|MaxRetentionSec|MaxFileSec|RateLimitIntervalSec|RateLimitBurst)[[:space:]]*=' \
  || true

echo
echo "--- 5. Journal filesystem capacity ---"
df -h /var/log/journal

echo
echo "JOURNAL_CONTENT_DISPLAYED=NO"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

journal でも一致は0件でした。使っている量は 89.0MB、ファイルシステムの空きは 39GB（使用率15%）です。調べた形のほかの、知らない形の秘密の情報まで無いとは言えません。

# 第2章　journal の設定と保存の期間

## 2.1　いまの設定

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNALD EFFECTIVE CONFIGURATION AUDIT ====="

echo
echo "--- 1. Journald configuration files ---"
find /etc/systemd/journald.conf.d /usr/lib/systemd/journald.conf.d \
  -maxdepth 1 -type f -printf '%p\n' 2>/dev/null | sort

echo
echo "--- 2. Main configuration ---"
sed -n '1,220p' /etc/systemd/journald.conf

echo
echo "--- 3. Drop-in configurations ---"
for f in /etc/systemd/journald.conf.d/*.conf \
         /usr/lib/systemd/journald.conf.d/*.conf; do
  [ -f "$f" ] || continue
  echo "### $f"
  sed -n '1,180p' "$f"
done

echo
echo "--- 4. Compiled defaults ---"
systemd-analyze cat-config systemd/journald.conf

echo
echo "--- 5. Runtime journald properties ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p MemoryCurrent \
  -p TasksCurrent \
  -p FragmentPath

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 設定 | いま |
|---|---|
| Storage | `auto`（既定） |
| Compress | `yes`（既定） |
| Seal | `yes`（既定） |
| SystemMaxUse | 指定なし |
| SystemKeepFree | 指定なし |
| SystemMaxFiles | 既定の100 |
| MaxRetentionSec | 指定なし |

容量の上限は、はっきり決めておらず、systemd の既定に任せている状態でした。

## 2.2　保存の状態と整合性

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL ARCHIVE AND STORAGE AUDIT ====="

echo
echo "--- 1. Journal storage directories ---"
stat -c '%A %U:%G %n' \
  /var/log/journal \
  /run/log/journal 2>/dev/null || true

echo
echo "--- 2. Journal files by type ---"
find /var/log/journal -type f \
  -printf '%f %s bytes %u:%g %m\n' 2>/dev/null |
  sort

echo
echo "--- 3. Active and archived journal counts ---"
find /var/log/journal -type f -name '*.journal' |
  wc -l

find /var/log/journal -type f -name '*.journal~' |
  wc -l

echo
echo "--- 4. Journal verification (read-only) ---"
journalctl --verify --no-pager 2>&1 |
  tail -30

echo
echo "--- 5. Current journal usage ---"
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "JOURNAL_MODIFIED=NO"
echo "VACUUM_EXECUTED=NO"
echo "SERVICES_RESTARTED=NO"
```

永続の保存は `/var/log/journal`、ファイルは17個（異常に終わったときの `.journal~` が1個）、すべて `root:systemd-journal`・`640`、整合性の検査は表示されたファイルすべて合格でした。`Unused data (entry_offset==0)` は、使われていないデータがあるという知らせで、壊れているという意味ではありません。

## 2.3　何日分あるか

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL RETENTION PERIOD AUDIT ====="

echo
echo "--- 1. Available boot history ---"
journalctl --list-boots --no-pager

echo
echo "--- 2. Oldest journal timestamp ---"
journalctl --no-pager -o short-unix |
  head -1 | sed -E 's/^[0-9]+\.[0-9]+ /TIMESTAMP=/'

echo
echo "--- 3. Newest journal timestamp ---"
journalctl --no-pager -n 1 -o short-unix |
  sed -E 's/^[0-9]+\.[0-9]+ /TIMESTAMP=/'

echo
echo "--- 4. Journal file age and size ---"
find /var/log/journal -type f -name '*.journal*' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "--- 5. Logrotate last execution timestamps ---"
grep -E '^(/var/log/(syslog|auth\.log)) ' \
  /var/lib/logrotate/status 2>/dev/null || true

echo
echo "--- 6. Current disk usage ---"
df -h /var/log/journal
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== VM230: JOURNAL TIMESTAMP AND VOLUME AUDIT ====="

echo
echo "--- 1. Oldest journal entry ---"
journalctl --no-pager -o short-iso-precise |
  head -1

echo
echo "--- 2. Newest journal entry ---"
journalctl --no-pager -n 1 -o short-iso-precise

echo
echo "--- 3. Entries per boot ---"
journalctl --list-boots --no-pager

echo
echo "--- 4. Entries by priority ---"
for p in 0 1 2 3 4 5 6 7; do
  printf "priority=%s count=" "$p"
  journalctl -p "$p" --no-pager -o cat 2>/dev/null | wc -l
done

echo
echo "--- 5. Journal size ---"
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 最も古い記録 | 2026-11-20 07:38:48 UTC |
| 最も新しい記録 | 2026-11-23 23:10:13 UTC |
| 期間 | 約4日 |
| 記録の数 | 46,133 |
| 起動の履歴 | 11回 |
| 使っている量 | 89MB |

# 第3章　容量の上限を設定する

## 3.1　変える前の確認

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNALD CHANGE PRECHECK ====="

echo
echo "--- 1. systemd version ---"
systemd --version | head -2

echo
echo "--- 2. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p Restart \
  -p FragmentPath

echo
echo "--- 3. Existing local drop-ins ---"
find /etc/systemd/journald.conf.d \
  -maxdepth 1 -type f -printf '%f\n' 2>/dev/null || true

echo
echo "--- 4. Existing local settings ---"
grep -RInE \
  '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|MaxRetentionSec)[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 5. Supported journald configuration options ---"
man journald.conf 2>/dev/null |
  col -b |
  grep -A5 -E 'SystemMaxUse=|SystemKeepFree=|SystemMaxFileSize=|MaxRetentionSec=' |
  head -50

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

systemd は 255.4 で、使う設定の項目に対応していました。ローカルの drop-in も、容量の設定もまだありません。`systemd-journald.service` は `Restart=always` ですが、設定を反映するための再起動は別に判断します。決めた値は次のとおりです。

```ini
[Journal]
SystemMaxUse=512M
SystemKeepFree=2G
SystemMaxFileSize=64M
```

## 3.2　設定のファイルを足す

既存のログの削除・変更、journald の再起動・reload はしません。

> **実行先：VM 230**

```bash
echo "===== VM230: APPLY JOURNALD RETENTION CONFIGURATION ====="

python3 - <<'PY'
import os
from pathlib import Path

directory = Path("/etc/systemd/journald.conf.d")
target = directory / "60-ai-defense-retention.conf"

os.makedirs(directory, mode=0o755, exist_ok=True)

content = (
    "[Journal]\n"
    "SystemMaxUse=512M\n"
    "SystemKeepFree=2G\n"
    "SystemMaxFileSize=64M\n"
)

fd = os.open(
    target,
    os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW,
    0o644,
)

try:
    os.write(fd, content.encode())
    os.fsync(fd)
    os.fchown(fd, 0, 0)
    os.fchmod(fd, 0o644)
finally:
    os.close(fd)

dirfd = os.open(directory, os.O_RDONLY | os.O_DIRECTORY)
try:
    os.fsync(dirfd)
finally:
    os.close(dirfd)

print("CONFIGURATION_CREATED=YES")
print(f"PATH={target}")
PY

echo
echo "--- 1. Configuration file ---"
stat -c '%A %U:%G %n' \
  /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

cat /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

echo
echo "--- 2. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)=' || true

echo
echo "--- 3. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID

echo
echo "CONFIGURATION_ADDED=YES"
echo "JOURNAL_VACUUMED=NO"
echo "JOURNALD_RESTARTED=NO"
echo "JOURNALD_RELOADED=NO"
```

| 設定 | 実効の値 |
|---|---:|
| `SystemMaxUse` | 512MB |
| `SystemKeepFree` | 2GB |
| `SystemMaxFileSize` | 64MB |

ファイルは `/etc/systemd/journald.conf.d/60-ai-defense-retention.conf`（`root:root`・`644`）です。journald の PID は変わっていません（まだ動いているプロセスには反映されていない）。

## 3.3　反映の前の点検

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNALD CONFIGURATION PRE-APPLY AUDIT ====="

echo
echo "--- 1. Current journal usage ---"
journalctl --disk-usage

echo
echo "--- 2. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)='

echo
echo "--- 3. Configuration file integrity ---"
sha256sum /etc/systemd/journald.conf.d/60-ai-defense-retention.conf
stat -c '%A %U:%G %s %n' \
  /etc/systemd/journald.conf.d/60-ai-defense-retention.conf

echo
echo "--- 4. Journald process state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

いまの使用量 89.0MB は上限の 512MB より十分に小さいので、反映してもすぐに古いログが消されることはありません。

## 3.4　journald を再起動する

短い間、ログの収集に影響することがあります。既存のログの削除（vacuum）や設定の変更はしません。

> **実行先：VM 230**

```bash
echo "===== VM230: RESTART JOURNALD TO APPLY RETENTION CONFIGURATION ====="

echo
echo "--- 1. Restart journald ---"
systemctl restart systemd-journald.service
RESTART_STATUS=$?
echo "RESTART_COMMAND_STATUS=$RESTART_STATUS"

echo
echo "--- 2. Service runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p Result

echo
echo "--- 3. Effective configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^(SystemMaxUse|SystemKeepFree|SystemMaxFileSize)='

echo
echo "--- 4. Journal availability and usage ---"
journalctl --disk-usage
journalctl -n 3 --no-pager -o short-iso

echo
echo "--- 5. Filesystem free space ---"
df -h /var/log/journal

echo
echo "CONFIGURATION_APPLY_ATTEMPTED=YES"
echo "JOURNAL_VACUUMED=NO"
```

| 項目 | 結果 |
|---|---|
| 再起動 | 成功（status 0） |
| 新しい MainPID | `2572` |
| 状態 | `active (running)`、Result `success`、NRestarts 0 |
| 上限・空き・ファイルの上限 | 512MB・2GB・64MB |
| journal の起動の記録 | あり |

## 3.5　再起動のあとの整合性

> **実行先：VM 230**

```bash
echo "===== VM230: POST-RESTART JOURNAL INTEGRITY AUDIT ====="

echo
echo "--- 1. Journal file integrity verification ---"
journalctl --verify --no-pager 2>&1 |
  awk '
    /PASS:/ { pass++ }
    /FAIL:/ { fail++ }
    /Unused data/ { unused++ }
    END {
      print "JOURNAL_FILES_PASS=" pass
      print "JOURNAL_FILES_FAIL=" fail
      print "UNUSED_DATA_NOTICES=" unused
      if (fail > 0) print "INTEGRITY_RESULT=FAIL"
      else if (pass > 0) print "INTEGRITY_RESULT=PASS"
      else print "INTEGRITY_RESULT=UNKNOWN"
    }
  '

echo
echo "--- 2. Journald errors since restart ---"
for priority in err warning; do
  count=$(journalctl --since "2026-11-23 23:15:09 UTC" \
    -u systemd-journald.service \
    -p "$priority" --no-pager -o cat 2>/dev/null | wc -l)
  echo "JOURNALD_${priority^^}_COUNT=$count"
done

echo
echo "--- 3. Journald runtime state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 4. AI Defense Manager service state ---"
systemctl show ai-defense-manager.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 5. Local health endpoint ---"
curl --silent --show-error \
  --max-time 5 \
  --output /dev/null \
  --write-out 'HEALTH_HTTP_STATUS=%{http_code}\n' \
  http://127.0.0.1:8000/health

echo
echo "--- 6. Current journal usage ---"
journalctl --disk-usage

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "WAZUH_REQUESTS=NO"
echo "OLLAMA_REQUESTS=NO"
```

| 確かめたこと | 結果 |
|---|---:|
| journal のファイルの検査 合格 | 18件 |
| journal のファイルの検査 不合格 | 0件 |
| `Unused data` の知らせ | 31件 |
| journald のエラー・警告 | 0件 |
| AI Defense Manager | `active (running)`、再起動 0、`/health` は `HTTP 200` |

# 第4章　ログの管理の全体

## 4.1　保存の場所と logrotate

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL STORAGE AND LOGROTATE AUDIT ====="

echo
echo "--- 1. Journal directory permissions ---"
stat -c '%A %a %U:%G %n' \
  /var/log/journal \
  /run/log/journal

echo
echo "--- 2. Journal files: ownership, permissions and sizes ---"
find /var/log/journal \
  -type f \
  -printf '%M %u:%g %s %p\n' |
  sort

echo
echo "--- 3. Active and archived journal files ---"
find /var/log/journal \
  -type f \
  \( -name '*.journal' -o -name '*.journal~' \) \
  -printf '%f\n' |
  sort

echo
echo "--- 4. Journald storage and retention settings ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|MaxRetentionSec|MaxFileSec)=' ||
  true

echo
echo "--- 5. Logrotate journald-related configuration references ---"
grep -RInE \
  '(/var/log/journal|systemd-journald|journalctl|journal.*rotate)' \
  /etc/logrotate.conf \
  /etc/logrotate.d \
  2>/dev/null || true

echo
echo "--- 6. Journald capacity-related messages ---"
journalctl -u systemd-journald.service \
  --since "2026-11-23 23:15:09 UTC" \
  --no-pager -o cat |
  grep -Ei 'max|limit|space|vacuum|rotation|journal started' |
  tail -30

echo
echo "--- 7. Current journal usage and filesystem ---"
journalctl --disk-usage
df -h /var/log/journal

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "LOGROTATE_EXECUTED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

`/var/log/journal`・`/run/log/journal` は `root:systemd-journal`・`2755`、journal のファイルは `640` で、logrotate が journal を直接さわる設定はありませんでした。

## 4.2　容量と保存の期間

> **実行先：VM 230**

```bash
echo "===== VM230: JOURNAL RETENTION CAPACITY AUDIT ====="

echo
echo "--- 1. Journal file time ranges ---"
journalctl --file=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal \
  --no-pager -o short-iso -n 1

echo
echo "--- 2. Overall journal time range ---"
journalctl --no-pager -o short-iso --reverse -n 1
journalctl --no-pager -o short-iso -n 1

echo
echo "--- 3. Journal file inventory count ---"
find /var/log/journal -type f -name '*.journal*' | wc -l

echo
echo "--- 4. Filesystem inode capacity ---"
df -i /var/log/journal

echo
echo "--- 5. Journal retention settings ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|MaxRetentionSec|MaxFileSec)=' ||
  true

echo
echo "--- 6. Current journal usage ---"
journalctl --disk-usage

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== VM230: JOURNAL GLOBAL TIME RANGE VERIFICATION ====="

echo
echo "--- 1. Earliest journal timestamp ---"
journalctl --no-pager -o short-iso |
  head -1

echo
echo "--- 2. Latest journal timestamp ---"
journalctl --no-pager -o short-iso |
  tail -1

echo
echo "--- 3. Boot history ---"
journalctl --list-boots --no-pager

echo
echo "--- 4. Journal file verification summary ---"
journalctl --verify --no-pager 2>&1 |
  awk '
    /PASS:/ { pass++ }
    /FAIL:/ { fail++ }
    /Unused data/ { unused++ }
    END {
      print "PASS=" pass
      print "FAIL=" fail
      print "UNUSED_DATA_NOTICES=" unused
    }
  '

echo
echo "--- 5. Current journald state ---"
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
```

| 項目 | 結果 |
|---|---|
| 最も古い記録 | 2026-11-20 07:38:48 UTC |
| 最も新しい記録 | 2026-11-23 23:17:01 UTC |
| 期間 | 約3日15時間38分 |
| ディスクの空き | 39GB |
| inode の使用率 | 4% |

## 4.3　logrotate

> **実行先：VM 230**

```bash
echo "===== VM230: LOG MANAGEMENT CROSS-SYSTEM AUDIT ====="

echo
echo "--- 1. Global logrotate configuration ---"
sed -n '1,200p' /etc/logrotate.conf

echo
echo "--- 2. Rsyslog rotation configuration ---"
sed -n '1,200p' /etc/logrotate.d/rsyslog

echo
echo "--- 3. Logrotate configuration inventory ---"
find /etc/logrotate.d \
  -maxdepth 1 -type f \
  -printf '%M %u:%g %s %f\n' |
  sort

echo
echo "--- 4. Logrotate timer and service ---"
systemctl show logrotate.timer \
  -p ActiveState -p SubState -p NextElapseUSecRealtime -p LastTriggerUSec

systemctl show logrotate.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo
echo "--- 5. Logrotate execution history ---"
journalctl -u logrotate.service \
  --no-pager -n 15 -o short-iso

echo
echo "--- 6. Logrotate state file metadata ---"
stat -c '%A %a %U:%G %s %n' /var/lib/logrotate/status

echo
echo "--- 7. Current syslog and auth.log files ---"
find /var/log \
  -maxdepth 1 \
  -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%M %u:%g %s %f\n' |
  sort

echo
echo "--- 8. Filesystem usage ---"
df -h /var/log
df -i /var/log

echo
echo "LOGROTATE_EXECUTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
```

```bash
echo "===== VM230: LOGROTATE STATIC VALIDATION ====="

echo
echo "--- 1. Logrotate version ---"
logrotate --version

echo
echo "--- 2. Configuration syntax validation (debug mode) ---"
logrotate --debug /etc/logrotate.conf 2>&1 |
  tail -80

echo
echo "--- 3. Rsyslog log rotation ownership ---"
stat -c '%A %a %U:%G %n' \
  /var/log/syslog \
  /var/log/syslog.1 \
  /var/log/auth.log \
  /var/log/auth.log.1

echo
echo "--- 4. Rotation state for syslog and auth.log ---"
grep -E '/var/log/(syslog|auth.log)' \
  /var/lib/logrotate/status || true

echo
echo "--- 5. Duplicate rotation definitions ---"
grep -RInE \
  '/var/log/(syslog|auth.log)' \
  /etc/logrotate.conf \
  /etc/logrotate.d \
  2>/dev/null || true

echo
echo "LOGROTATE_EXECUTED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "STATE_FILE_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

| 項目 | 結果 |
|---|---|
| logrotate | 3.21.0 |
| 周期・世代 | 毎週・4世代 |
| 圧縮 | gzip、`delaycompress` |
| 空のログ | 切り替えない |
| rsyslog の対象 | 6種類、postrotate で rsyslog に知らせる |
| 重複した定義 | なし |
| ログの所有者・権限 | `syslog:adm`・`640` |

## 4.4　rsyslog

> **実行先：VM 230**

```bash
echo "===== VM230: RSYSLOG RUNTIME HEALTH AUDIT ====="

echo
echo "--- 1. Rsyslog service state ---"
systemctl show rsyslog.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts -p Result

echo
echo "--- 2. Rsyslog process identity ---"
ps -o pid,ppid,user,group,comm -C rsyslogd

echo
echo "--- 3. Rsyslog configuration validation ---"
rsyslogd -N1

echo
echo "--- 4. Journald forwarding configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*ForwardToSyslog=' || true

echo
echo "--- 5. Rsyslog routing configuration ---"
grep -RInE \
  'auth,authpriv|syslog|/var/log/auth.log|ForwardToSyslog' \
  /etc/rsyslog.conf /etc/rsyslog.d \
  2>/dev/null || true

echo
echo "--- 6. Recent rsyslog service errors ---"
journalctl -u rsyslog.service \
  -p err --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso

echo
echo "--- 7. Recent log file modification times ---"
stat -c '%y %s %n' \
  /var/log/syslog /var/log/auth.log

echo
echo "LOG_FILES_MODIFIED=NO"
echo "RSYSLOG_RESTARTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
```

rsyslog は `active (running)`（MainPID `774`、再起動 0、`syslog` のユーザー）、`rsyslogd -N1` の構文の検査は合格、journald からの転送（`ForwardToSyslog=yes`）・auth.log と syslog の振り分けは正常で、エラーはありませんでした。

# おわりに

第61部で、ログに秘密の情報が残っていないことを確かめ、journal の容量の上限を設定しました。

| 項目 | 結果 |
|---|---|
| ログの秘密の点検 | syslog・auth.log・journal の一致は0件 |
| journal の上限 | `SystemMaxUse=512M`・`SystemKeepFree=2G`・`SystemMaxFileSize=64M`（`60-ai-defense-retention.conf`） |
| 反映 | journald を再起動、整合性の検査は18件合格・不合格0 |
| syslog | 週ごと・4世代・圧縮、`syslog:adm`・`640` |

journald の設定に `Seal=yes`（既定）とありましたが、実際に封印の鍵が使われているかは、次の第62部で確かめます。ログの改ざんを見つけられるようにするためです。
