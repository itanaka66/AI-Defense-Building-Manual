# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 3: Moving to VM 240 and Checking
# Section: 3.1 Checks on the pve Side
# Run on: pve
# Script 1 of chapter 3 in this part

echo "===== PVE: VM240 TRANSFER SOURCE AND HOST IDENTITY PREFLIGHT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify source files ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY"

echo
echo "--- 2. Verify source journal hash ---"
sha256sum "$JOURNAL"

echo
echo "--- 3. Verify source key hash (hash only; never display key) ---"
sha256sum "$KEY"

echo
echo "--- 4. Retrieve VM240 ED25519 host key ---"
SCAN="$(ssh-keyscan -t ed25519 192.168.0.222 2>/dev/null)"
if [ -z "$SCAN" ]; then
    echo "HOST_KEY_SCAN=FAILED"
    exit 1
fi

printf '%s\n' "$SCAN" | ssh-keygen -lf -
ACTUAL="$(printf '%s\n' "$SCAN" | ssh-keygen -lf - | awk '{print $2}')"
EXPECTED="SHA256:EgIQy0eg6otMhyALG3QvpE5YbGslDJllQZSwi/KWxHw"

if [ "$ACTUAL" = "$EXPECTED" ]; then
    echo "VM240_HOST_KEY_MATCH=PASS"
else
    echo "VM240_HOST_KEY_MATCH=FAIL"
    exit 1
fi

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "REMOTE_FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
