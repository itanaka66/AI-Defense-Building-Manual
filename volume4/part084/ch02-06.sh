# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 84 — Chapter 2: Investigating the FSS Verification Failures
# Section: 2.3 Whether the Journals Can Be Read
# Run on: VM 230
# Script 6 of chapter 2 in this part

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
