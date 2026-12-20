# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 4: Final Check in Three Places
# Section: 4.3 VM 230
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== VM230: FINAL FSS ORIGIN AUDIT ====="

KEY="/root/fss-verification-key-20261124.txt"
ARCHIVE="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system@a5afdaa8e8854b2dadf2e328b59278c6-0000000000005850-000660fbd4d4fbe3.journal"
CURRENT="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169/system.journal"

echo
echo "--- 1. Host identity and systemd ---"
hostname
date -u '+UTC_TIME=%Y-%m-%dT%H:%M:%SZ'
systemd --version | head -n 1

echo
echo "--- 2. Verify source archive and key metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' "$ARCHIVE" "$KEY" || exit 1

echo
echo "--- 3. Verify source archive SHA256 ---"
sha256sum "$ARCHIVE"
ARCHIVE_HASH="$(sha256sum "$ARCHIVE" | awk '{print $1}')"

if [ "$ARCHIVE_HASH" = "cc1afcff0a9a8608a344ae43298a60ad212236d87c78235f400f7b3e170b96da" ]; then
    echo "VM230_ARCHIVE_HASH_MATCH=PASS"
else
    echo "VM230_ARCHIVE_HASH_MATCH=FAIL"
    exit 1
fi

echo
echo "--- 4. Inspect archived journal FSS header ---"
journalctl --header --file="$ARCHIVE" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 5. Re-verify archived journal cryptographically ---"
journalctl --verify --verify-key="$(cat "$KEY")" --file="$ARCHIVE"
ARCHIVE_STATUS=$?
echo "VM230_ARCHIVE_VERIFY_EXIT_STATUS=$ARCHIVE_STATUS"

echo
echo "--- 6. Inspect current system journal FSS header ---"
journalctl --header --file="$CURRENT" |
    grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"

exit "$ARCHIVE_STATUS"
