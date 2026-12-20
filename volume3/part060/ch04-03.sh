# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 4: Log Destinations and Permissions
# Section: 4.2 Journal Permissions and Retention
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== VM230: JOURNAL FILE PERMISSION AUDIT ====="

echo
echo "--- 1. Journal files ---"
find /var/log/journal -type f \
  -printf '%M %u:%g %s %p\n' 2>/dev/null

echo
echo "--- 2. Journal directory tree permissions ---"
find /var/log/journal -type d \
  -printf '%M %u:%g %p\n' 2>/dev/null

echo
echo "--- 3. Effective journald settings ---"
systemd-analyze cat-config systemd/journald.conf

echo
echo "--- 4. Journal runtime limits ---"
systemctl show systemd-journald.service \
  -p MemoryCurrent -p TasksCurrent -p LimitNOFILE \
  --no-pager

echo
echo "READ_ONLY=YES"
echo "JOURNAL_FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
