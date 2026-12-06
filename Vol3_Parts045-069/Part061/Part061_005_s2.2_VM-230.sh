echo "===== VM230: JOURNAL ARCHIVE AND STORAGE AUDIT ====="

echo
echo "--- 1. Journal storage directories ---"
stat -c '%A %U:%G %n' \
  /var/log/journal \
  /run/log/journal 2>/dev/null || true

echo
echo "--- 2. Journal files by type ---"
find /var/log/journal -type f \
  -printf '%f %s bytes %u:%g %m\n' 2>/dev/null |
  sort

echo
echo "--- 3. Active and archived journal counts ---"
find /var/log/journal -type f -name '*.journal' |
  wc -l

find /var/log/journal -type f -name '*.journal~' |
  wc -l

echo
echo "--- 4. Journal verification (read-only) ---"
journalctl --verify --no-pager 2>&1 |
  tail -30

echo
echo "--- 5. Current journal usage ---"
journalctl --disk-usage

echo
echo "READ_ONLY=YES"
echo "JOURNAL_MODIFIED=NO"
echo "VACUUM_EXECUTED=NO"
echo "SERVICES_RESTARTED=NO"
