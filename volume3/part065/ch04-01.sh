# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 4: Final Check in Three Places
# Section: 4.1 VM 240
# Run on: VM 240
# Script 1 of chapter 4 in this part

echo "===== VM240: FINAL READ-ONLY FSS AUDIT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Verification material metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY"

echo
echo "--- 3. SHA256 integrity ---"
sha256sum "$JOURNAL" "$KEY"

echo
echo "--- 4. Archive FSS header ---"
journalctl --header --file="$JOURNAL" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 5. Repeat cryptographic verification ---"
journalctl --verify \
    --verify-key="$(cat "$KEY")" \
    --file="$JOURNAL"
VERIFY_STATUS=$?

echo
echo "FINAL_AUDIT_VERIFY_EXIT_STATUS=$VERIFY_STATUS"

if [ "$VERIFY_STATUS" -eq 0 ]; then
    echo "FINAL_AUDIT_RESULT=PASS"
else
    echo "FINAL_AUDIT_RESULT=FAIL"
fi

echo
echo "FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"

exit "$VERIFY_STATUS"
