# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 2: Investigating the FSS Verification Failures
# Section: 2.2 Comparing the Headers
# Run on: VM 230
# Script 4 of chapter 2 in this part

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
