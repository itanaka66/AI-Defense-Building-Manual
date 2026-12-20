# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 1: Final Check of Who Can Read the Logs
# Section: 1.3 Integrity and Persistent Storage
# Run on: VM 230
# Script 3 of chapter 1 in this part

echo "===== VM230: LOG INTEGRITY AND PERSISTENCE AUDIT ====="

echo
echo "--- 1. Journald sealing configuration ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Seal|Storage|SystemMaxUse|SystemKeepFree|SystemMaxFileSize)=' || true

echo
echo "--- 2. Journal verification ---"
journalctl --verify --no-pager 2>&1 | tail -35

echo
echo "--- 3. Log file immutable attributes ---"
lsattr \
  /var/log/syslog \
  /var/log/auth.log \
  /var/log/journal 2>&1

echo
echo "--- 4. Filesystem mount options ---"
findmnt -T /var/log -o TARGET,SOURCE,FSTYPE,OPTIONS

echo
echo "--- 5. Log filesystem capacity ---"
df -h /var/log
df -i /var/log

echo
echo "--- 6. Rsyslog output destinations ---"
grep -RInE '^[[:space:]]*[^#].*(/var/log/|@@?[^[:space:]]+)' \
  /etc/rsyslog.conf /etc/rsyslog.d \
  2>/dev/null || true

echo
echo "--- 7. Journal file count and size ---"
find /var/log/journal -type f \
  \( -name '*.journal' -o -name '*.journal~' \) \
  -printf '%s %p\n' 2>/dev/null |
  awk '{count++; total+=$1} END {
    printf "FILE_COUNT=%d\nTOTAL_BYTES=%d\nTOTAL_MiB=%.2f\n",
    count, total, total/1048576
  }'

echo
echo "JOURNAL_FILES_MODIFIED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
