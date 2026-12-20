# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 3: Moving to VM 240 and Checking
# Section: 3.2 Moving
# Run on: pve
# Script 2 of chapter 3 in this part

echo "===== PVE: TRANSFER FSS VERIFICATION MATERIAL TO VM240 ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"
KNOWN="/root/.ssh/known_hosts_vm240_fss_20261124"
EXPECTED="SHA256:EgIQy0eg6otMhyALG3QvpE5YbGslDJllQZSwi/KWxHw"

echo
echo "--- 1. Pin verified VM240 host key ---"
SCAN="$(ssh-keyscan -t ed25519 192.168.0.222 2>/dev/null)"
ACTUAL="$(printf '%s\n' "$SCAN" | ssh-keygen -lf - | awk '{print $2}')"

if [ "$ACTUAL" != "$EXPECTED" ]; then
    echo "HOST_KEY_MATCH=FAIL"
    exit 1
fi

printf '%s\n' "$SCAN" > "$KNOWN"
chmod 600 "$KNOWN"
echo "HOST_KEY_MATCH=PASS"

echo
echo "--- 2. Transfer journal archive ---"
scp -o UserKnownHostsFile="$KNOWN" \
    -o StrictHostKeyChecking=yes \
    "$JOURNAL" ag@192.168.0.222:/home/ag/
JOURNAL_STATUS=$?
echo "JOURNAL_TRANSFER_STATUS=$JOURNAL_STATUS"

if [ "$JOURNAL_STATUS" -ne 0 ]; then
    echo "TRANSFER=FAILED"
    exit "$JOURNAL_STATUS"
fi

echo
echo "--- 3. Transfer FSS verification key ---"
scp -o UserKnownHostsFile="$KNOWN" \
    -o StrictHostKeyChecking=yes \
    "$KEY" ag@192.168.0.222:/home/ag/
KEY_STATUS=$?
echo "KEY_TRANSFER_STATUS=$KEY_STATUS"

if [ "$KEY_STATUS" -ne 0 ]; then
    echo "TRANSFER=PARTIAL"
    exit "$KEY_STATUS"
fi

echo
echo "TRANSFER=COMPLETED"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "SOURCE_FILES_MODIFIED=NO"
