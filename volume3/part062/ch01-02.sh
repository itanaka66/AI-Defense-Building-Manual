# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 1: Final Check of Who Can Read the Logs
# Section: 1.2 The Journal
# Run on: VM 230
# Script 2 of chapter 1 in this part

echo "===== VM230: JOURNAL ACCESS CONTROL AUDIT ====="

echo
echo "--- 1. Journal-related group membership ---"
getent group systemd-journal
getent group adm
id ai-defense
id aidefense
id syslog

echo
echo "--- 2. Persistent journal directory ---"
if [ -d /var/log/journal ]; then
  namei -l /var/log/journal
  stat -c '%A %a %U:%G %n' /var/log/journal
else
  echo "PERSISTENT_JOURNAL_DIRECTORY=ABSENT"
fi

echo
echo "--- 3. Runtime journal directory ---"
if [ -d /run/log/journal ]; then
  namei -l /run/log/journal
  stat -c '%A %a %U:%G %n' /run/log/journal
else
  echo "RUNTIME_JOURNAL_DIRECTORY=ABSENT"
fi

echo
echo "--- 4. Journal file ownership and permissions ---"
find /var/log/journal /run/log/journal \
  -type f \( -name '*.journal' -o -name '*.journal~' \) \
  -exec stat -c '%A %a %U:%G %s %n' {} + \
  2>/dev/null | head -60

echo
echo "--- 5. Journal directory ACL ---"
getfacl -cp /var/log/journal /run/log/journal \
  2>/dev/null || true

echo
echo "--- 6. Journal access policy ---"
systemd-analyze cat-config systemd/journald.conf |
  grep -E '^[[:space:]]*(Storage|ReadKMsg|Seal|ForwardToSyslog)=' || true

echo
echo "JOURNAL_FILES_MODIFIED=NO"
echo "ACL_MODIFIED=NO"
echo "PERMISSIONS_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
