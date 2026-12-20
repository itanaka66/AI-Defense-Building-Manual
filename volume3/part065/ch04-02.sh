# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 4: Final Check in Three Places
# Section: 4.2 pve
# Run on: pve
# Script 2 of chapter 4 in this part

echo "===== PVE: FINAL FSS SOURCE PRESERVATION AUDIT ====="

JOURNAL="/root/fss-independent-system-20261124.journal"
KEY="/root/fss-verification-key-20261124.txt"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Source file metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$JOURNAL" "$KEY" || exit 1

echo
echo "--- 3. Source SHA256 integrity ---"
JOURNAL_HASH="$(sha256sum "$JOURNAL" | awk '{print $1}')"
KEY_HASH="$(sha256sum "$KEY" | awk '{print $1}')"

echo "JOURNAL_SHA256=$JOURNAL_HASH"
echo "KEY_SHA256=$KEY_HASH"

if [ "$JOURNAL_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ] &&
   [ "$KEY_HASH" = "35918d59c7591bcf90b40600fd82d792fcb058f063cf7d624cf720408c0c22d3" ]; then
    echo "PVE_SOURCE_HASH_MATCH=PASS"
else
    echo "PVE_SOURCE_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 4. Archive header compatibility ---"
journalctl --header --file="$JOURNAL" 2>&1 |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):|unknown extensions|corruption detected'

echo
echo "PVE_SOURCE_FILES_MODIFIED=NO"
echo "KEY_CONTENT_DISPLAYED=NO"
