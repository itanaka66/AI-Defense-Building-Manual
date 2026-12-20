# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 3: Moving to VM 240 and Checking
# Section: 3.4 Placing Them in a Root-Only Location
# Run on: VM 240
# Script 4 of chapter 3 in this part

echo "===== VM240: INSTALL FSS VERIFICATION MATERIAL ====="

SRC_JOURNAL="/home/ag/fss-independent-system-20261124.journal"
SRC_KEY="/home/ag/fss-verification-key-20261124.txt"
DST_JOURNAL="/root/fss-independent-system-20261124.journal"
DST_KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Check destination paths ---"
for f in "$DST_JOURNAL" "$DST_KEY"; do
    if [ -e "$f" ]; then
        echo "DESTINATION_ALREADY_EXISTS=$f"
        exit 1
    fi
done

echo
echo "--- 2. Copy verified files into root-only area ---"
install -o root -g root -m 600 "$SRC_JOURNAL" "$DST_JOURNAL" || exit 1
install -o root -g root -m 600 "$SRC_KEY" "$DST_KEY" || exit 1

echo
echo "--- 3. Verify installed file hashes ---"
sha256sum "$DST_JOURNAL" "$DST_KEY"

JOURNAL_HASH="$(sha256sum "$DST_JOURNAL" | awk '{print $1}')"
KEY_HASH="$(sha256sum "$DST_KEY" | awk '{print $1}')"

[ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ] || exit 1
[ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ] || exit 1

echo
echo "--- 4. Verify ownership and permissions ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$DST_JOURNAL" "$DST_KEY"

echo
echo "ROOT_COPY_HASH_MATCH=PASS"
echo "ROOT_COPY_PERMISSIONS=SET"
echo "SOURCE_FILES_PRESERVED=YES"
echo "KEY_CONTENT_DISPLAYED=NO"
