# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 2: Investigating the FSS Verification Failures
# Section: 2.2 Comparing the Headers
# Run on: VM 230
# Script 5 of chapter 2 in this part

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
