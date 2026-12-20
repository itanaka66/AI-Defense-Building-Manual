# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 4: Whether the Failures Are Fixed in Place
# Section: 4.1 Verification Results So Far
# Run on: VM 230
# Script 2 of chapter 4 in this part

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
