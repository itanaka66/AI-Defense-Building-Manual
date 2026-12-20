# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 4: Log Management as a Whole
# Section: 4.1 Storage Locations and logrotate
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== VM230: JOURNAL STORAGE AND LOGROTATE AUDIT ====="

echo
echo "--- 1. Journal directory permissions ---"
stat -c '%A %a %U:%G %n' \
  /var/log/journal \
  /run/log/journal

echo
echo "--- 2. Journal files: ownership, permissions and sizes ---"
find /var/log/journal \
  -type f \
  -printf '%M %u:%g %s %p\n' |
  sort

echo
echo "--- 3. Active and archived journal files ---"
find /var/log/journal \
  -type f \
  \( -name '*.journal' -o -name '*.journal~' \) \
  -printf '%f\n' |
  sort

echo
echo "--- 4. Journald storage and retention settings ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize|SystemMaxFiles|MaxRetentionSec|MaxFileSec)=' ||
  true

echo
echo "--- 5. Logrotate journald-related configuration references ---"
grep -RInE \
  '(/var/log/journal|systemd-journald|journalctl|journal.*rotate)' \
  /etc/logrotate.conf \
  /etc/logrotate.d \
  2>/dev/null || true

echo
echo "--- 6. Journald capacity-related messages ---"
journalctl -u systemd-journald.service \
  --since "2026-11-23 23:15:09 UTC" \
  --no-pager -o cat |
  grep -Ei 'max|limit|space|vacuum|rotation|journal started' |
  tail -30

echo
echo "--- 7. Current journal usage and filesystem ---"
journalctl --disk-usage
df -h /var/log/journal

echo
echo "CONFIGURATION_MODIFIED=NO"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "LOGROTATE_EXECUTED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "SERVICES_RESTARTED=NO"
