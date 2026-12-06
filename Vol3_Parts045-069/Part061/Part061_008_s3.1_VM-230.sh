echo "===== VM230: JOURNALD CHANGE PRECHECK ====="

echo
echo "--- 1. systemd version ---"
systemd --version | head -2

echo
echo "--- 2. Journald service state ---"
systemctl show systemd-journald.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p Restart \
  -p FragmentPath

echo
echo "--- 3. Existing local drop-ins ---"
find /etc/systemd/journald.conf.d \
  -maxdepth 1 -type f -printf '%f\n' 2>/dev/null || true

echo
echo "--- 4. Existing local settings ---"
grep -RInE \
  '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|MaxRetentionSec)[[:space:]]*=' \
  /etc/systemd/journald.conf \
  /etc/systemd/journald.conf.d \
  2>/dev/null || true

echo
echo "--- 5. Supported journald configuration options ---"
man journald.conf 2>/dev/null |
  col -b |
  grep -A5 -E 'SystemMaxUse=|SystemKeepFree=|SystemMaxFileSize=|MaxRetentionSec=' |
  head -50

echo
echo "READ_ONLY=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
