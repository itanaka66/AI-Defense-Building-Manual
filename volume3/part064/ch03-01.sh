# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 64 — Chapter 3: Switching the Journal
# Run on: VM 230
# Script 1 of chapter 3 in this part

echo "===== VM230: APPROVED JOURNAL ROTATION AND FSS VERIFICATION ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Execute approved journal rotation ---"
journalctl --rotate
ROTATE_STATUS=$?
echo "ROTATE_EXIT_STATUS=$ROTATE_STATUS"

if [ "$ROTATE_STATUS" -ne 0 ]; then
    echo "ROTATION_FAILED=YES"
    exit "$ROTATE_STATUS"
fi

echo
echo "--- 2. Current system journal header ---"
journalctl --header --file="$JDIR/system.journal"

echo
echo "--- 3. Current user journal headers ---"
for f in "$JDIR"/user-*.journal; do
    [ -f "$f" ] || continue
    echo
    echo "FILE=$f"
    journalctl --header --file="$f" |
      grep -E '^(State|Compatible flags|Incompatible flags|Objects|Tag objects|Entry objects):'
done

echo
echo "--- 4. Journal files created or archived ---"
find "$JDIR" -maxdepth 1 -type f \
  \( -name 'system*.journal' -o -name 'user-*.journal' \) \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "VACUUM_OR_DELETION=NO"
echo "SERVICE_RESTARTED=NO"
