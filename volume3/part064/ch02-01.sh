# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 64 — Chapter 2: Why the Tags Were 0
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: FSS KEY AND JOURNAL CREATION TIMELINE ====="

JDIR="/var/log/journal/b21f0e30faf4447bbe59cc1be7a0b169"
FSS="$JDIR/fss"
JOURNAL="$JDIR/system.journal"

echo
echo "--- 1. FSS key metadata (contents hidden) ---"
stat -c 'PATH=%n%nOWNER=%U:%G MODE=%a SIZE=%s%nBIRTH=%w%nMTIME=%y' "$FSS"

echo
echo "--- 2. Current journal metadata ---"
stat -c 'PATH=%n%nOWNER=%U:%G MODE=%a SIZE=%s%nBIRTH=%w%nMTIME=%y' "$JOURNAL"

echo
echo "--- 3. Journald startup time ---"
systemctl show systemd-journald.service \
  -p ActiveState -p MainPID -p ExecMainStartTimestamp

echo
echo "--- 4. FSS-related journald messages ---"
journalctl -u systemd-journald.service \
  --since "2026-11-24 00:00:00" --no-pager -o short-iso |
  grep -iE 'seal|fss|journal|key|error|fail|warning' |
  tail -n 80

echo
echo "--- 5. Effective Seal configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -n -i -B3 -A3 'Seal'

echo
echo "FSS_KEY_CONTENT_DISPLAYED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
