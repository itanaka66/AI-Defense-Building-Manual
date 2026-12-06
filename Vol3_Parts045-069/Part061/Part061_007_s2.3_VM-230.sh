echo "===== VM230: JOURNAL TIMESTAMP AND VOLUME AUDIT ====="

echo
echo "--- 1. Oldest journal entry ---"
journalctl --no-pager -o short-iso-precise |
  head -1

echo
echo "--- 2. Newest journal entry ---"
journalctl --no-pager -n 1 -o short-iso-precise

echo
echo "--- 3. Entries per boot ---"
journalctl --list-boots --no-pager

echo
echo "--- 4. Entries by priority ---"
for p in 0 1 2 3 4 5 6 7; do
  printf "priority=%s count=" "$p"
  journalctl -p "$p" --no-pager -o cat 2>/dev/null | wc -l
done

echo
echo "--- 5. Journal size ---"
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "JOURNAL_VACUUMED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
