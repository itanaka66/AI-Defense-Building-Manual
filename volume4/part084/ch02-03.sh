# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 2: Investigating the FSS Verification Failures
# Section: 2.1 What Is Failing
# Run on: VM 230
# Script 3 of chapter 2 in this part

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
