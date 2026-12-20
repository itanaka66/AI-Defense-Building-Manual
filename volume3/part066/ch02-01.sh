# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 2: Deciding the Verification Targets
# Section: 2.1 Journal Files
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: FSS AUTOMATION TARGET DISCOVERY ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"

echo
echo "--- 1. Journal directory metadata ---"
stat -c 'OWNER=%U:%G MODE=%a PATH=%n' "$JDIR"

echo
echo "--- 2. Archived system journal inventory ---"
find "$JDIR" -maxdepth 1 -type f \
  -name 'system@*.journal' \
  -printf 'OWNER=%u:%g MODE=%m SIZE=%s FILE=%f\n' |
  sort

echo
echo "--- 3. Current system journal metadata ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s PATH=%n' \
  "$JDIR/system.journal"

echo
echo "--- 4. Existing systemd timer inventory ---"
systemctl list-timers --all --no-pager

echo
echo "--- 5. Existing custom systemd unit inventory ---"
systemctl list-unit-files --type=service --no-pager |
  grep -Ei 'ai-defense|fss|journal|audit' || true

echo
echo "JOURNAL_CONTENT_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "DATABASE_ACCESSED=NO"
echo "SECRETS_DISPLAYED=NO"
