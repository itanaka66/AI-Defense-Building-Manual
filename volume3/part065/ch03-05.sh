# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 3: Moving to VM 240 and Checking
# Section: 3.5 Checking on VM 240
# Run on: VM 240
# Script 5 of chapter 3 in this part

echo "===== VM240: INDEPENDENT FSS ARCHIVE VERIFICATION ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify systemd version ---"
systemd --version | head -n 1

echo
echo "--- 2. Inspect archived journal header ---"
journalctl --header --file="$JOURNAL" | grep -E '^(File path|State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 3. Verify FSS authenticity ---"
journalctl --verify \
    --verify-key="$(cat "$KEY")" \
    --file="$JOURNAL"
VERIFY_STATUS=$?

echo
echo "VM240_FSS_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "VM240_INDEPENDENT_FSS_VERIFICATION=PASS"
else
    echo "VM240_INDEPENDENT_FSS_VERIFICATION=FAIL"
fi

echo "KEY_CONTENT_DISPLAYED=NO"
echo "ARCHIVE_MODIFIED=NO"
exit "$VERIFY_STATUS"
