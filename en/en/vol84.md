---
title: "AI Autonomous Cyber Defense System | Build Manual | Volume 4"
subtitle: "Part 84: Checking the DB Migration and the FSS Verification Failures"
author: "Isamu Tanaka"
lang: en-US
---

# Introduction

## About This Book

This is Part 84 of Volume 4 of the "AI Autonomous Cyber Defense System Build Manual". In Part 83 we started watching for execution timeouts. Here we check how the DB migration of execution states is built, and the DB backups. Along the way we found that the FSS (log tampering detection) verification run every 15 minutes since Part 66 was failing, so we investigate the situation.

Everything is done read-only; journals, keys, settings and services are not changed. Key contents are not displayed.

## Notation

- Commands and programs are shown exactly as they were used in the build. They have not been modified. (Only Japanese comments inside the code have been translated into English.)
- Where to run each step is shown in "Run on".
  - **VM 230**: ai-defense-manager (root)

> **Caution:** Pasting a long check all at once sometimes mixed up the output so that it could not be read. In that case, split the checks into smaller pieces.

# Chapter 1: Checking the DB Migration and Backups

## 1.1 DB Initialization and State Transitions

> **Run on: VM 230**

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

The main state changes begin with `BEGIN IMMEDIATE`, put the original state in the `WHERE` of the update to detect concurrent updates, and commit the audit log and the state change in the same transaction.

## 1.2 Migration and Backups

> **Run on: VM 230**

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

| Item checked | Result |
|---|---|
| Migration tests | there are tests for keeping old records, accepting new states, rejecting invalid states, double runs, foreign keys and rollback on failure |
| Backups of the AI Defense Manager DB | **there is no dedicated timer, service or script** (`dpkg-db-backup.timer` is for the OS package DB) |
| Judging whether migration is done | judged by whether the required state strings are contained in the table definition; `PRAGMA user_version` is `0`, and versions are not managed |

For an SQLite DB in WAL mode, copying only the DB file while it is running does not produce a consistent backup. SQLite's online backup feature or the like must be used (it is built in Part 93).

## 1.3 DB Processing at Startup

> **Run on: VM 230**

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

Each time the API starts, `lifespan()` runs `initialize_database()` → `initialize_api_token_store()` in that order. DB initialization sets up WAL, creates tables and indexes, checks for the addition of `audit_logs.reason`, and migrates execution states.

## 1.4 The FSS Verification Service Is Failing

> **Run on: VM 230**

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

**`ai-defense-fss-verify.service` was `failed` (exit code `1`).** The timer is running, but the verification itself was failing.

# Chapter 2: Investigating the FSS Verification Failures

## 2.1 What Is Failing

> **Run on: VM 230**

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

> **Run on: VM 230**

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

It was not a defect in the verification script; verification of the journals itself was failing (`Tag failed verification`, `File corruption detected`).

> **Run on: VM 230**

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

| Failed archive | Size | Failure position |
|---|---:|---:|
| `system@1c3b2949...63e4...journal` | 8 MiB | 1,869,760 bytes |
| `system@59f1765e...6a83...journal` | 8 MiB | 1,869,760 bytes |
| `system@cabdbc4d...880f...journal` | 16 MiB | 1,869,760 bytes |

All three are `SEALED` and `SEALED_CONTINUOUS` journals, and they failed at **the same position (the first TAG)**. The verification key was there, with permissions readable only by root. There were no disk I/O or EXT4 errors in the kernel log.

## 2.2 Comparing the Headers

> **Run on: VM 230**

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

> **Run on: VM 230**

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

The three failed archives and an archive that passed verification had the same Machine ID, compatibility flags (`SEALED SEALED_CONTINUOUS TAIL_ENTRY_BOOT_ID`) and header size. Since the passing archive verifies with the same verification key, **a mismatch of the verification key as a whole, or sealing being broken across the board, is unlikely**.

## 2.3 Whether the Journals Can Be Read

> **Run on: VM 230**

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

The last log entries of all three could be read with `journalctl`. However, ordinary reading and FSS verification are separate processes; being readable does not prove that they are cryptographically correct.

# Chapter 3: The Relationship Between the Failed Archives and Boots

## 3.1 The journald Records

> **Run on: VM 230**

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

> **Run on: VM 230**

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

At 06:47 UTC and 07:01 UTC on November 24, journald judged the active `system.journal` to be "corrupted or uncleanly shut down", moved it aside and replaced it with a new file. The first archive that fails verification begins right after that.

## 3.2 Boot History

> **Run on: VM 230**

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

> **Run on: VM 230**

```bash
echo "===== BOOT -3: FINAL EVENTS ====="
journalctl -b -3 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT -2: FINAL EVENTS ====="
journalctl -b -2 -e --no-pager -o short-iso | tail -100

echo
echo "===== BOOT END REVIEW COMPLETE ====="
```

| Boot (UTC) | Last record | Corresponding failed archive |
|---|---|---|
| 11/24 06:47:12 | 06:52:39 | — |
| 11/24 07:01:15 | 07:14:02 | `1c3b...` (07:01–07:14) |
| 11/24 07:20:32 | 20:55:01 | `59f1...` (07:20–20:55) |
| 11/24 21:02:58 | continues until 11/27 | `cabd...` |

On the morning of November 24, VM 230 repeatedly started and stopped within a short time. At the end of the 06:47 boot there is no record of a proper shutdown (`Powering off` and the like).

> **Caution:** When this was compared with the records on the Proxmox side in the original build, the starts and stops of VM 230 accompanied reboots of the Proxmox host (`startall`, `stopall`). The cause of the host reboots is a separate matter from building this defense system, so it is not covered in this book.

# Chapter 4: Whether the Failures Are Fixed in Place

## 4.1 Verification Results So Far

> **Run on: VM 230**

```bash
echo "===== ALL RECORDED FSS VERIFICATION RESULTS ====="

journalctl -u ai-defense-fss-verify.service \
  --no-pager -o cat |
  grep -E '^(FSS_VERIFICATION_START=|FILE=|TAG_OBJECTS=|RESULT=VERIFY_PASS|RESULT=VERIFY_FAIL|VERIFY_PASS_COUNT=|VERIFY_FAIL_COUNT=|FSS_VERIFICATION_STATUS=)' |
  tail -240

echo
echo "===== FSS LOG EXTRACTION COMPLETE ====="
```

> **Run on: VM 230**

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

| Target | TAG count | Result |
|---|---:|---|
| `system@a5af...5850...journal` (archive) | 9 | passed |
| `system.journal` (current journal) | 105–110 | passed |
| `system@1c3b...63e4...journal` | 5 | failed |
| `system@59f1...6a83...journal` | 58 | failed |
| `system@cabd...880f...journal` | 135 | failed |

Between 04:18 and 09:09 UTC on November 27, the same three files failed at the same position every time, about every 15 minutes. The passing archive and the current journal passed every time. It is reasonable to see this not as writes still being corrupted, but as **a verification mismatch fixed in those three archives**.

## 4.2 Storage Records

> **Run on: VM 230**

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

> **Run on: VM 230**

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

> **Run on: VM 230**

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

| Item | Result |
|---|---|
| ext4 error records | none |
| Recent kernel I/O errors | none |
| Cumulative I/O error count of the virtual disk (`ioerr_cnt`) | `0x31` (49); when they occurred is unknown, and it did not increase while measured |

There was not enough evidence that a storage fault was the cause.

# Closing Notes

In Part 84 we checked the DB migration and backups, and investigated the FSS verification failures.

| Item | Result |
|---|---|
| DB migration | transactions and tests are in order; there is no version management (`user_version`) |
| DB backups | **none** (built in Part 93) |
| FSS verification | only the three archives created on November 24 keep failing at the first TAG (1,869,760 bytes); the other archive and the current journal pass |
| When the failed archives were made | coincides with the repeated starts and stops in which VM 230 did not shut down properly |
| Cause | not identified (there is also no evidence of a storage fault) |

The three failed archives are left as they are, neither deleted nor repaired (see the Missing Information Memo).

In the next part, Part 85, we review the AI Defense Manager tests and add `/ready`, which reports whether it is ready.
