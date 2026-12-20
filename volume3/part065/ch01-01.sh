# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 65 — Chapter 1: Moving the Sealed Journal to pve
# Section: 1.1 Creating an Archive for Verification
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: APPROVED FSS VERIFICATION SNAPSHOT ROTATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Rotate journal ---"
journalctl --rotate
ROTATE_STATUS=$?
echo "ROTATE_EXIT_STATUS=$ROTATE_STATUS"

if [ "$ROTATE_STATUS" -ne 0 ]; then
    echo "ROTATION_FAILED=YES"
    exit "$ROTATE_STATUS"
fi

echo
echo "--- 2. Identify newest archived system journal ---"
ARCHIVE="$(find "$JDIR" -maxdepth 1 -type f \
  -name 'system@*.journal' -printf '%T@ %p\n' |
  sort -nr | head -n 1 | cut -d' ' -f2-)"

if [ -z "$ARCHIVE" ]; then
    echo "ARCHIVE_NOT_FOUND=YES"
    exit 1
fi

echo "ARCHIVE_PATH=$ARCHIVE"

echo
echo "--- 3. Verify archive FSS header ---"
journalctl --header --file="$ARCHIVE" |
  grep -E '^(State|Compatible flags|Incompatible flags|Tag objects):'

echo
echo "--- 4. Archive metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s MTIME=%y' "$ARCHIVE"

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "JOURNAL_DELETION=NO"
echo "SERVICE_RESTARTED=NO"
