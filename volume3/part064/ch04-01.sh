# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 64 — Chapter 4: Checking with the Verification Key
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== VM230: FSS VERIFICATION OF SEALED CURRENT JOURNAL ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
KEY="/root/fss-verification-key-20261124.txt"
JOURNAL="$JDIR/system.journal"

echo
echo "--- 1. Confirm current journal is FSS sealed ---"
journalctl --header --file="$JOURNAL" |
  grep -E '^(State|Compatible flags|Tag objects):'

echo
echo "--- 2. Verify current journal using FSS verification key ---"
journalctl --verify \
  --verify-key="$(cat "$KEY")" \
  --file="$JOURNAL"
VERIFY_STATUS=$?
echo "FSS_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
