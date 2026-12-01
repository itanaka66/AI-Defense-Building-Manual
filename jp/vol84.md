---
title: "AI自律型サイバー防御システム 構築マニュアル 第4巻"
subtitle: "第84部　DB の移行の点検と FSS の検証の失敗"
author: "田中勇"
lang: ja-JP
---

# はじめに

## 本書について

本書は「AI自律型サイバー防御システム 構築マニュアル」第4巻の第84部です。第83部で、実行の時間切れの見張りを動かしました。ここでは、実行の状態の DB の移行の作りと、DB のバックアップを点検します。その途中で、第66部で動かした FSS（ログの改ざんの検知）の15分ごとの検証が失敗していることが分かったので、その状況を調べます。

すべて読み取りだけで行い、ジャーナル・鍵・設定・サービスは変えません。鍵の中身は表示しません。

## 本書の表記

- コマンドやプログラムは、構築時に実際に使用したものをそのまま掲載しています。改変していません。
- 実行先は、各手順の「実行先」に示します。
  - **VM 230**：ai-defense-manager（root）

> **注意：** 長い確認を一度に貼り付けると、出力が混ざって読めないことがありました。そのときは確認を小さく分けてください。

# 第1章　DB の移行とバックアップの点検

## 1.1　DB の初期化と状態の移り変わり

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. DATABASE INITIALIZATION ====="
python3 - <<'PY'
from pathlib import Path

p = Path("app/services/analysis_history.py")
s = p.read_text()
start = s.find("def initialize_database")
if start < 0:
    print("INITIALIZE_DATABASE_NOT_FOUND")
else:
    next_def = s.find("\ndef ", start + 1)
    print(s[start:next_def if next_def >= 0 else len(s)])
PY

echo
echo "===== 2. EXECUTION GATEWAY: TABLE DEFINITIONS ====="
grep -nE -C 8 \
  'CREATE TABLE|CREATE INDEX|execution_records|execution_audit' \
  app/services/execution_gateway.py

echo
echo "===== 3. EXECUTION GATEWAY: STATUS TRANSITIONS ====="
grep -nE -C 5 \
  'def .*execution|UPDATE execution_records|INSERT INTO execution_records|status[[:space:]]*=' \
  app/services/execution_gateway.py

echo
echo "===== 4. TRANSACTION CONTROL ====="
grep -nE -C 3 \
  'BEGIN IMMEDIATE|BEGIN|commit\(|rollback\(|with conn|_connection\(' \
  app/services/execution_gateway.py app/services/analysis_history.py

echo
echo "===== 5. BACKUP REFERENCES ====="
grep -R -n -i -E \
  'backup|sqlite.*backup|VACUUM INTO|wal_checkpoint|ai-defense\.db' \
  app scripts tests 2>/dev/null | head -160
```

主な状態の変更は `BEGIN IMMEDIATE` で始まり、更新の `WHERE` に元の状態を入れて同時の更新を見つけ、監査ログと状態の変更を同じトランザクションで確定していました。

## 1.2　移行とバックアップ

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. COMPLETE EXECUTION MIGRATION ====="
sed -n '1,125p' app/services/execution_gateway.py

echo
echo "===== 2. MIGRATION TEST COVERAGE ====="
grep -nE -C 4 \
  'migrat|foreign_key|rollback|preserv|execution_records_new|initialize_database|user_version' \
  tests/test_execution_gateway.py tests/test_execution_timeout_monitor.py

echo
echo "===== 3. BACKUP-RELATED SYSTEMD TIMERS ====="
systemctl list-timers --all --no-pager | grep -Ei 'NEXT|backup|sqlite|defense|fs'

echo
echo "===== 4. BACKUP-RELATED SYSTEMD SERVICES ====="
systemctl list-unit-files --type=service --no-pager | grep -Ei 'backup|sqlite|defense|fs'

echo
echo "===== 5. BACKUP SCRIPT CANDIDATES ====="
find /etc/systemd/system /usr/local/sbin /usr/local/bin /opt/ai-defense-manager \
  -maxdepth 3 -type f \
  \( -iname '*backup*' -o -iname '*sqlite*' \) \
  -print 2>/dev/null | sort

echo
echo "===== 6. DATABASE INITIALIZATION CALL SITES ====="
grep -R -n \
  'initialize_database()' \
  app tests 2>/dev/null | head -100

echo
echo "===== 7. READ-ONLY INSPECTION COMPLETE ====="
```

| 点検した項目 | 結果 |
|---|---|
| 移行のテスト | 古い記録の保持・新しい状態の受け入れ・不正な状態の拒否・二重の実行・外部キー・失敗時のロールバックのテストがある |
| AI Defense Manager の DB のバックアップ | **専用のタイマー・サービス・スクリプトが無い**（`dpkg-db-backup.timer` は OS のパッケージの DB 用） |
| 移行済みの判定 | 必須の状態の文字列がテーブルの定義に含まれるかで判定。`PRAGMA user_version` は `0` で、版の管理はしていない |

WAL モードの SQLite の DB は、動いている間に DB のファイルだけを写しても、整ったバックアップになりません。SQLite のオンラインのバックアップの機能などを使う必要があります（第93部で作ります）。

## 1.3　起動のときの DB の処理

> **実行先：VM 230**

```bash
cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLICATION STARTUP ====="
sed -n '65,115p' app/main.py

echo
echo "===== 2. SQLITE CONNECTION CONFIGURATION ====="
sed -n '1,145p' app/services/analysis_history.py

echo
echo "===== 3. COMPLETE MIGRATION TESTS ====="
sed -n '410,540p' tests/test_execution_gateway.py

echo
echo "===== 4. SYSTEMD SERVICE EXECUTION METADATA ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ExecStart -p WorkingDirectory \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "===== 5. SQLITE CONFIGURATION DROP-IN ====="
sed -n '1,160p' /etc/systemd/system/ai-defense-manager.service.d/20-sqlite.conf

echo
echo "===== 6. DATABASE FILE METADATA ====="
stat -c '%A %U:%G %s bytes %n' \
  /opt/ai-defense-manager/data \
  /opt/ai-defense-manager/data/ai-defense.db \
  2>/dev/null

echo
echo "===== 7. READ-ONLY SQLITE PRAGMA CHECK ====="
python3 - <<'PY'
import sqlite3
from pathlib import Path

p = Path("/opt/ai-defense-manager/data/ai-defense.db")
uri = f"file:{p}?mode=ro"
conn = sqlite3.connect(uri, uri=True, timeout=5)
try:
    for pragma in ("journal_mode", "user_version", "foreign_keys"):
        value = conn.execute(f"PRAGMA {pragma}").fetchone()[0]
        print(f"{pragma}={value}")
finally:
    conn.close()
PY

echo
echo "===== 8. INSPECTION COMPLETE ====="
```

API が起動するたびに、`lifespan()` で `initialize_database()` → `initialize_api_token_store()` の順に動きます。DB の初期化では、WAL の設定・テーブルとインデックスの作成・`audit_logs.reason` の追加の確認・実行の状態の移行が行われます。

## 1.4　FSS の検証のサービスが失敗している

> **実行先：VM 230**

```bash
echo "===== 1. FSS VERIFY SERVICE DEFINITION ====="
systemctl cat ai-defense-fss-verify.service

echo
echo "===== 2. FSS VERIFY TIMER DEFINITION ====="
systemctl cat ai-defense-fss-verify.timer

echo
echo "===== 3. FSS SERVICE STATUS ====="
systemctl show ai-defense-fss-verify.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo
echo "===== 4. DATA AND BACKUP-RELATED MOUNTS ====="
findmnt -T /opt/ai-defense-manager/data
df -hT /opt/ai-defense-manager/data

echo
echo "===== 5. BACKUP DIRECTORY CANDIDATES ====="
find /var/backups /srv /mnt /opt \
  -maxdepth 3 -type d \
  \( -iname '*backup*' -o -iname '*snapshot*' \) \
  -print 2>/dev/null | sort

echo
echo "===== 6. DATABASE SIDE FILE METADATA ====="
find /opt/ai-defense-manager/data -maxdepth 1 -type f \
  \( -name 'ai-defense.db*' \) \
  -exec stat -c '%A %U:%G %s bytes %n' {} \;

echo
echo "===== 7. READ-ONLY BACKUP AUDIT COMPLETE ====="
```

**`ai-defense-fss-verify.service` が `failed`（終了コード `1`）でした。** タイマーは動いていますが、検証そのものが失敗していました。

# 第2章　FSS の検証の失敗を調べる

## 2.1　失敗の中身

> **実行先：VM 230**

```bash
echo "===== 1. FSS SCRIPT METADATA ====="
stat -c '%A %U:%G %s bytes %n' /usr/local/sbin/ai-defense-fss-verify
file /usr/local/sbin/ai-defense-fss-verify

echo
echo "===== 2. FSS SCRIPT CONTENT (SENSITIVE LINES REDACTED) ====="
awk '
  BEGIN { IGNORECASE=1 }
  /secret|token|password|private.?key|BEGIN.*KEY/ {
    print NR ": [REDACTED]"
    next
  }
  { print NR ": " $0 }
' /usr/local/sbin/ai-defense-fss-verify | head -240

echo
echo "===== 3. FSS SERVICE RECENT LOG ====="
journalctl -u ai-defense-fss-verify.service \
  -n 40 --no-pager -o short-iso

echo
echo "===== 4. FSS TIMER STATE ====="
systemctl show ai-defense-fss-verify.timer \
  -p ActiveState -p SubState -p UnitFileState \
  -p LastTriggerUSec -p NextElapseUSecRealtime

echo
echo "===== 5. FSS AUDIT COMPLETE ====="
```

> **実行先：VM 230**

```bash
echo "===== 1. ALL VERIFICATION FAILURES FROM LAST RUN ====="
journalctl -u ai-defense-fss-verify.service \
  --since "2026-11-27 08:38:00 UTC" \
  --until "2026-11-27 08:39:00 UTC" \
  --no-pager -o cat |
  grep -E -C 3 \
  'VERIFY_FAIL|Tag failed|corruption detected|FAIL:|VERIFY_PASS|VERIFICATION_STATUS'

echo
echo "===== 2. KNOWN CORRUPTED JOURNAL METADATA ====="
TARGET="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"

stat -c '%A %U:%G %s bytes %y %n' "$TARGET"

echo
echo "===== 3. KNOWN CORRUPTED JOURNAL SHA256 ====="
sha256sum "$TARGET"

echo
echo "===== 4. JOURNAL DIRECTORY FILE METADATA ====="
find /var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169 \
  -maxdepth 1 -type f -name 'system@*.journal' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "===== 5. INSPECTION COMPLETE ====="
```

検証のスクリプトの不具合ではなく、ジャーナルの検証そのものが失敗していました（`Tag failed verification`・`File corruption detected`）。

> **実行先：VM 230**

```bash
JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY="/root/fss-verification-key-20261124.txt"

echo "===== 1. HASH ALL THREE FAILED JOURNALS ====="
sha256sum \
  "$JDIR/system@1c3b2949ae914d99935e33241bb890be-00000000000063e4-0006610046c8d702.journal" \
  "$JDIR/system@59f1765ef5db490ba1321f2fa5a6e430-0000000000006a83-000661008bb9a1e9.journal" \
  "$JDIR/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"

echo
echo "===== 2. VERIFICATION KEY METADATA ONLY ====="
stat -c '%A %U:%G %s bytes mtime=%y %n' "$KEY"
if test -r "$KEY" && test -s "$KEY"; then
  echo "KEY_READABLE_AND_NONEMPTY=YES"
else
  echo "KEY_READABLE_AND_NONEMPTY=NO"
fi

echo
echo "===== 3. JOURNAL DIRECTORY METADATA ====="
stat -c '%A %U:%G %n' "$JDIR"

echo
echo "===== 4. KERNEL STORAGE AND FILESYSTEM ERRORS ====="
journalctl -k --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso |
  grep -Ei 'I/O error|buffer I/O|blk_update|EXT4-fs error|journal aborted|corrupt|nvme.*(error|reset)|ata.*error|medium error' |
  tail -100 || true

echo
echo "===== 5. READ-ONLY EVIDENCE COLLECTION COMPLETE ====="
```

| 失敗したアーカイブ | 大きさ | 失敗の位置 |
|---|---:|---:|
| `system@1c3b2949...63e4...journal` | 8 MiB | 1,869,760バイト |
| `system@59f1765e...6a83...journal` | 8 MiB | 1,869,760バイト |
| `system@cabdbc4d...880f...journal` | 16 MiB | 1,869,760バイト |

3つとも `SEALED`・`SEALED_CONTINUOUS` のジャーナルで、**同じ位置（最初の TAG）**で失敗していました。検証の鍵はあり、root だけが読める権限でした。カーネルのログに、ディスクの I/O や EXT4 のエラーはありませんでした。

## 2.2　ヘッダーを比べる

> **実行先：VM 230**

```bash
JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo "===== 1. SYSTEMD VERSION ====="
systemd --version | head -2

echo
echo "===== 2. JOURNALD CONFIGURATION (RELEVANT SETTINGS) ====="
grep -RniE '^[[:space:]]*(Seal|Storage|SystemMaxUse|SystemMaxFileSize|MaxFileSec|SyncIntervalSec|Compress|ForwardToSyslog)[[:space:]]*=' \
  /etc/systemd/journald.conf /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "===== 3. FAILED JOURNAL HEADERS ====="
for f in \
  "$JDIR/system@1c3b2949ae914d99935e33241bb890be-00000000000063e4-0006610046c8d702.journal" \
  "$JDIR/system@59f1765ef5db490ba1321f2fa5a6e430-0000000000006a83-000661008bb9a1e9.journal" \
  "$JDIR/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"
do
  echo "--- $(basename "$f") ---"
  journalctl --header --file="$f" 2>&1 |
    grep -E '^(File path|File ID|Machine ID|Boot ID|Sequence Number ID|State|Compatible flags|Incompatible flags|Header size|Arena size|Data hash table size|Field hash table size|Tail sequence number|Head sequence number|Tag objects):'
done

echo
echo "===== 4. KNOWN GOOD ARCHIVED JOURNAL HEADER ====="
journalctl --header \
  --file="$JDIR/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal" \
  2>&1 |
  grep -E '^(File path|File ID|Machine ID|Boot ID|Sequence Number ID|State|Compatible flags|Incompatible flags|Header size|Arena size|Data hash table size|Field hash table size|Tail sequence number|Head sequence number|Tag objects):'

echo
echo "===== 5. JOURNALD SERVICE STATUS ====="
systemctl show systemd-journald.service \
  -p ActiveState -p SubState -p MainPID -p NRestarts

echo
echo "===== 6. READ-ONLY INVESTIGATION COMPLETE ====="
```

> **実行先：VM 230**

```bash
JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo "===== 1. COMPLETE HEADER METADATA: FAILED FILES ====="
for f in \
  "$JDIR/system@1c3b2949ae914d99935e33241bb890be-00000000000063e4-0006610046c8d702.journal" \
  "$JDIR/system@59f1765ef5db490ba1321f2fa5a6e430-0000000000006a83-000661008bb9a1e9.journal" \
  "$JDIR/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"
do
  echo "--- $(basename "$f") ---"
  journalctl --header --file="$f" 2>&1
done

echo
echo "===== 2. COMPLETE HEADER METADATA: VERIFIED FILE ====="
journalctl --header \
  --file="$JDIR/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal" \
  2>&1

echo
echo "===== 3. EFFECTIVE JOURNALD CONFIGURATION ====="
systemd-analyze cat-config systemd/journald.conf 2>/dev/null |
  grep -Ei '^(# |[[:space:]]*(Seal|Storage|SystemMaxUse|SystemMaxFileSize|MaxFileSec|SyncIntervalSec|Compress)[[:space:]]*=)' ||
  true

echo
echo "===== 4. JOURNALD LOGS: SEALING AND FILE ERRORS ====="
journalctl -u systemd-journald.service \
  --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso |
  grep -Ei 'seal|FSS|rotate|vacuum|corrupt|error|fail|journal file' |
  tail -100 || true

echo
echo "===== 5. READ-ONLY INVESTIGATION COMPLETE ====="
```

失敗した3つと、検証に成功したアーカイブは、Machine ID・互換性の印（`SEALED SEALED_CONTINUOUS TAIL_ENTRY_BOOT_ID`）・ヘッダーの大きさが同じでした。成功したアーカイブも同じ検証の鍵で検証できているので、**検証の鍵全体の食い違いや、封印の機能が一律に壊れている見込みは低い**と考えられます。

## 2.3　ジャーナルは読めるか

> **実行先：VM 230**

```bash
JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
OFFSET=1869760

FILES=(
  "$JDIR/system@1c3b2949ae914d99935e33241bb890be-00000000000063e4-0006610046c8d702.journal"
  "$JDIR/system@59f1765ef5db490ba1321f2fa5a6e430-0000000000006a83-000661008bb9a1e9.journal"
  "$JDIR/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"
)

for FILE in "${FILES[@]}"; do
  echo
  echo "===== $(basename "$FILE") ====="
  echo "FILE_SIZE=$(stat -c '%s' "$FILE")"
  echo "OFFSET=$OFFSET"
  od -An -v -tx1 -j "$((OFFSET - 32))" -N 96 "$FILE"
done

echo
echo "===== READ-ONLY COMPARISON COMPLETE ====="
```

3つとも、`journalctl` で末尾のログを読み出せました。ただし、普通の読み出しと FSS の検証は別の処理で、読めることは暗号として正しいことの証明にはなりません。

# 第3章　失敗したアーカイブと起動の関係

## 3.1　journald の記録

> **実行先：VM 230**

```bash
echo "===== 1. RECORDED BOOT HISTORY ====="
journalctl --list-boots --no-pager

echo
echo "===== 2. SYSTEM BOOT / SHUTDOWN HISTORY ====="
last -xF 2>/dev/null | head -80

echo
echo "===== 3. JOURNALD EVENTS AROUND FIRST FAILURES ====="
journalctl --since "2026-11-24 06:30:00 UTC" \
  --until "2026-11-24 07:35:00 UTC" \
  -u systemd-journald.service --no-pager -o short-iso

echo
echo "===== 4. SYSTEM SHUTDOWN / REBOOT / STORAGE EVENTS ====="
journalctl --since "2026-11-23 00:00:00 UTC" \
  --until "2026-11-27 00:00:00 UTC" \
  --no-pager -o short-iso |
  grep -Ei 'systemd-shutdown|reboot|power.?off|shutdown|watchdog|unclean|I/O error|buffer I/O|EXT4-fs error|journal aborted|corrupt|reset' |
  tail -160 || true

echo
echo "===== 5. JOURNALD START COUNTERS ====="
systemctl show systemd-journald.service \
  -p ActiveEnterTimestamp -p ExecMainStartTimestamp \
  -p MainPID -p NRestarts -p Result

echo
echo "===== 6. READ-ONLY INVESTIGATION COMPLETE ====="
```

> **実行先：VM 230**

```bash
echo "===== JOURNALD EVENTS: 06:35-07:30 UTC ====="
journalctl -u systemd-journald \
  --since "2026-11-24 06:35:00 UTC" \
  --until "2026-11-24 07:30:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== JOURNALD EVENTS: 20:50-21:15 UTC ====="
journalctl -u systemd-journald \
  --since "2026-11-24 20:50:00 UTC" \
  --until "2026-11-24 21:15:00 UTC" \
  --no-pager -o short-iso

echo
echo "===== EVENT REVIEW COMPLETE ====="
```

11月24日 06:47 UTC と 07:01 UTC に、journald が動いている `system.journal` を「壊れているか、正しく閉じられていない（corrupted or uncleanly shut down）」と判定して、退避して新しいファイルに置き換えていました。その直後に、検証に失敗した最初のアーカイブが始まっています。

## 3.2　起動の履歴

> **実行先：VM 230**

```bash
echo "===== BOOT HISTORY ====="
journalctl --list-boots --no-pager

echo
echo "===== WTMP REBOOT / SHUTDOWN HISTORY ====="
if command -v last >/dev/null 2>&1; then
  last -x -F -n 40
else
  echo "last command unavailable"
fi

echo
echo "===== BOOT HISTORY REVIEW COMPLETE ====="
```

> **実行先：VM 230**

```bash
echo "===== BOOT -3: FINAL EVENTS ====="
journalctl -b -3 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT -2: FINAL EVENTS ====="
journalctl -b -2 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT END REVIEW COMPLETE ====="
```

| 起動（UTC） | 最後の記録 | 対応する失敗したアーカイブ |
|---|---|---|
| 11/24 06:47:12 | 06:52:39 | — |
| 11/24 07:01:15 | 07:14:02 | `1c3b...`（07:01〜07:14） |
| 11/24 07:20:32 | 20:55:01 | `59f1...`（07:20〜20:55） |
| 11/24 21:02:58 | 11/27 まで続く | `cabd...` |

11月24日の朝、VM 230 は短い間に起動と停止をくり返していました。06:47 の起動の終わりには、正しく止まった記録（`Powering off` など）がありません。

> **注意：** 構築時に Proxmox の側の記録と照らし合わせたところ、VM 230 の起動・停止は、Proxmox のホストの再起動に伴うもの（`startall`・`stopall`）でした。ホストが再起動した原因は、この防御システムの構築とは別の件なので、本書では扱いません。

# 第4章　失敗は固定したものか

## 4.1　これまでの検証の結果

> **実行先：VM 230**

```bash
echo "===== ALL RECORDED FSS VERIFICATION RESULTS ====="

journalctl -u ai-defense-fss-verify.service \
  --no-pager -o cat |
  grep -E '^(FSS_VERIFICATION_START=|FILE=|TAG_OBJECTS=|RESULT=VERIFY_PASS|RESULT=VERIFY_FAIL|VERIFY_PASS_COUNT=|VERIFY_FAIL_COUNT=|FSS_VERIFICATION_STATUS=)' |
  tail -240

echo
echo "===== FSS LOG EXTRACTION COMPLETE ====="
```

> **実行先：VM 230**

```bash
echo "===== FAILED FSS ARCHIVE METADATA ====="

JDIR=/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169

for f in \
  "$JDIR/system@1c3b2949ae914d99935e33241bb890be-00000000000063e4-0006610046c8d702.journal" \
  "$JDIR/system@59f1765ef5db490ba1321f2fa5a6e430-0000000000006a83-000661008bb9a1e9.journal" \
  "$JDIR/system@cabdbc4d8c19454cbbd3fdb007ace125-000000000000880f-0006610c08ff9903.journal"
do
  stat -c 'FILE=%n SIZE=%s INODE=%i MTIME=%y CTIME=%z' "$f"
  sha256sum "$f"
done

echo
echo "===== ARCHIVE METADATA CHECK COMPLETE ====="
```

| 対象 | TAG の数 | 結果 |
|---|---:|---|
| `system@a5af...5850...journal`（アーカイブ） | 9 | 合格 |
| `system.journal`（今のジャーナル） | 105〜110 | 合格 |
| `system@1c3b...63e4...journal` | 5 | 失敗 |
| `system@59f1...6a83...journal` | 58 | 失敗 |
| `system@cabd...880f...journal` | 135 | 失敗 |

11月27日 04:18〜09:09 UTC の間、約15分ごとに同じ3つのファイルが、毎回同じ位置で失敗していました。成功したアーカイブと今のジャーナルは毎回合格しています。今も書き込みが壊れ続けているのではなく、**3つのアーカイブに固定された検証の食い違い**と見るのが妥当です。

## 4.2　ストレージの記録

> **実行先：VM 230**

```bash
echo "===== JOURNAL STORAGE FILESYSTEM ====="
findmnt -T /var/log/journal -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "===== BLOCK DEVICE INFORMATION ====="
lsblk -o NAME,TYPE,FSTYPE,SIZE,RO,MOUNTPOINTS

echo
echo "===== EXT4 KERNEL EVENTS ====="
journalctl -k \
  --since "2026-11-20 00:00:00 UTC" \
  --no-pager -o short-iso |
grep -Ei 'EXT4-fs|I/O error|Buffer I/O|blk_update_request|nvme|ata.*error|reset|corrupt|journal abort' |
tail -120

echo
echo "===== FILESYSTEM DIAGNOSTICS COMPLETE ====="
```

> **実行先：VM 230**

```bash
echo "===== SCSI DEVICE IDENTITY ====="
cat /sys/block/sda/device/vendor 2>/dev/null
cat /sys/block/sda/device/model 2>/dev/null
cat /sys/block/sda/device/rev 2>/dev/null

echo
echo "===== SCSI DEVICE STATE ====="
cat /sys/block/sda/device/state 2>/dev/null
cat /sys/block/sda/ro 2>/dev/null

echo
echo "===== BLOCK DEVICE STATISTICS ====="
cat /sys/block/sda/stat

echo
echo "===== DEVICE ERROR COUNTERS ====="
for f in /sys/block/sda/device/timeout /sys/block/sda/device/iorequest_cnt /sys/block/sda/device/ioerr_cnt; do
  if [ -r "$f" ]; then
    printf '%s=' "$f"
    cat "$f"
  fi
done

echo
echo "===== DEVICE DIAGNOSTICS COMPLETE ====="
```

> **実行先：VM 230**

```bash
echo "===== SCSI / BLOCK I/O ERROR HISTORY ====="

journalctl -k --no-pager -o short-iso |
grep -Ei \
'scsi.*(error|fail|timeout|reset)|sd[a-z].*(error|fail|timeout|reset)|I/O error|Buffer I/O|blk_update_request|blk_mq|DID_ERROR|DID_TIME_OUT|hostbyte|sense key|medium error|hardware error|rejecting I/O|timing out command|device offline|device not ready' |
tail -200

echo
echo "===== CURRENT SCSI ERROR COUNTERS ====="
printf 'ioerr_cnt='
cat /sys/block/sda/device/ioerr_cnt
printf 'iorequest_cnt='
cat /sys/block/sda/device/iorequest_cnt

echo
echo "===== ERROR HISTORY CHECK COMPLETE ====="
```

| 項目 | 結果 |
|---|---|
| ext4 のエラーの記録 | 無し |
| 最近のカーネルの I/O エラー | 無し |
| 仮想ディスクの累計の I/O エラーの数（`ioerr_cnt`） | `0x31`（49）。時期は不明で、測った間には増えていない |

ストレージの障害が原因だとする証拠は足りませんでした。

# おわりに

第84部で、DB の移行とバックアップを点検し、FSS の検証の失敗を調べました。

| 項目 | 結果 |
|---|---|
| DB の移行 | トランザクション・テストは整っている。版の管理（`user_version`）は無い |
| DB のバックアップ | **無い**（第93部で作る） |
| FSS の検証 | 11月24日に作られた3つのアーカイブだけが、最初の TAG（1,869,760バイト）で失敗し続ける。ほかのアーカイブと今のジャーナルは合格 |
| 失敗したアーカイブの時期 | VM 230 が正しく止まらなかった起動・停止のくり返しと重なる |
| 原因 | 特定できていない（ストレージの障害の証拠も無い） |

失敗した3つのアーカイブは消したり直したりせず、そのまま残しています（不足情報メモ）。

次の第85部では、AI Defense Manager のテストを見直し、準備ができたかを返す `/ready` を足します。
