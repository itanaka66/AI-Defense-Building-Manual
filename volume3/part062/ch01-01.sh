# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 62 — Chapter 1: Final Check of Who Can Read the Logs
# Section: 1.1 syslog
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: LOG ACCESS CONTROL FINAL AUDIT ====="

echo
echo "--- 1. Log directory permissions ---"
namei -l /var/log/syslog
namei -l /var/log/auth.log

echo
echo "--- 2. Log directory ACL ---"
getfacl -cp /var/log 2>/dev/null
getfacl -cp /var/log/syslog /var/log/auth.log 2>/dev/null

echo
echo "--- 3. Log file permissions ---"
stat -c '%A %a %U:%G %n' \
  /var/log \
  /var/log/syslog \
  /var/log/auth.log \
  /var/log/syslog.1 \
  /var/log/auth.log.1

echo
echo "--- 4. Relevant group membership ---"
getent group adm
getent group syslog
id ai-defense
id aidefense
id syslog

echo
echo "--- 5. Rsyslog spool permissions ---"
namei -l /var/spool/rsyslog
stat -c '%A %a %U:%G %n' /var/spool/rsyslog

echo
echo "--- 6. Log access-related capabilities ---"
getcap -r /usr/sbin/rsyslogd /usr/bin/journalctl 2>/dev/null || true

echo
echo "LOG_FILES_MODIFIED=NO"
echo "ACL_MODIFIED=NO"
echo "PERMISSIONS_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
