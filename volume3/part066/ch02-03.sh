# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 2: Deciding the Verification Targets
# Section: 2.3 Checking the Current Journal as a Baseline
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== VM230: CURRENT SYSTEM JOURNAL FSS CRYPTOGRAPHIC BASELINE ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
CURRENT="$JDIR/system.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Confirm current journal FSS header ---"
journalctl --header --file="$CURRENT" |
  grep -E '^(State|Compatible flags|Tag objects):'

echo
echo "--- 2. Verify current journal with FSS key ---"
journalctl --verify \
  --verify-key="$(cat "$KEY")" \
  --file="$CURRENT"
VERIFY_STATUS=$?

echo
echo "CURRENT_JOURNAL_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "CURRENT_JOURNAL_FSS_BASELINE=PASS"
else
    echo "CURRENT_JOURNAL_FSS_BASELINE=FAIL"
fi

echo
echo "CURRENT_JOURNAL_MODIFIED=NO"
echo "JOURNAL_ROTATED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"

exit "$VERIFY_STATUS"
