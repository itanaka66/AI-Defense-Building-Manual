# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 3: Moving to VM 240 and Checking
# Section: 3.3 Confirming the Match on VM 240
# Run on: VM 240
# Script 3 of chapter 3 in this part

echo "===== VM240: VERIFY TRANSFERRED FSS MATERIAL ====="

JOURNAL="/home/ag/fss-independent-system-20261124.journal"
KEY="/home/ag/fss-verification-key-20261124.txt"

echo
echo "--- 1. Verify transferred files ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY" || exit 1

echo
echo "--- 2. Verify journal SHA256 ---"
JOURNAL_HASH="$(sha256sum "$JOURNAL" | awk '{print $1}')"
echo "JOURNAL_SHA256=$JOURNAL_HASH"
if [ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ]; then
    echo "JOURNAL_HASH_MATCH=PASS"
else
    echo "JOURNAL_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 3. Verify key SHA256 (content not displayed) ---"
KEY_HASH="$(sha256sum "$KEY" | awk '{print $1}')"
echo "KEY_SHA256=$KEY_HASH"
if [ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ]; then
    echo "KEY_HASH_MATCH=PASS"
else
    echo "KEY_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "TRANSFERRED_FILES_INTEGRITY=PASS"
echo "KEY_CONTENT_DISPLAYED=NO"
echo "FILES_MOVED_OR_MODIFIED=NO"
