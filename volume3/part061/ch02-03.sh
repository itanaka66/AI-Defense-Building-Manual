# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 2: Journal Settings and Retention
# Section: 2.3 How Many Days Are Kept
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== VM230: JOURNAL RETENTION PERIOD AUDIT ====="

echo
echo "--- 1. Available boot history ---"
journalctl --list-boots --no-pager

echo
echo "--- 2. Oldest journal timestamp ---"
journalctl --no-pager -o short-unix |
  head -1 | sed -E 's/^[0-9]+\.[0-9]+ /TIMESTAMP=/'

echo
echo "--- 3. Newest journal timestamp ---"
journalctl --no-pager -n 1 -o short-unix |
  sed -E 's/^[0-9]+\.[0-9]+ /TIMESTAMP=/'

echo
echo "--- 4. Journal file age and size ---"
find /var/log/journal -type f -name '*.journal*' \
  -printf '%TY-%Tm-%Td %TH:%TM:%TS %s %f\n' |
  sort

echo
echo "--- 5. Logrotate last execution timestamps ---"
grep -E '^(/var/log/(syslog|auth\.log)) ' \
  /var/lib/logrotate/status 2>/dev/null || true

echo
echo "--- 6. Current disk usage ---"
df -h /var/log/journal
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
