# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 4: Log Management as a Whole
# Section: 4.3 logrotate
# Run on: VM 230
# Script 5 of chapter 4 in this part

echo "===== VM230: LOGROTATE STATIC VALIDATION ====="

echo
echo "--- 1. Logrotate version ---"
logrotate --version

echo
echo "--- 2. Configuration syntax validation (debug mode) ---"
logrotate --debug /etc/logrotate.conf 2>&1 |
  tail -80

echo
echo "--- 3. Rsyslog log rotation ownership ---"
stat -c '%A %a %U:%G %n' \
  /var/log/syslog \
  /var/log/syslog.1 \
  /var/log/auth.log \
  /var/log/auth.log.1

echo
echo "--- 4. Rotation state for syslog and auth.log ---"
grep -E '/var/log/(syslog|auth.log)' \
  /var/lib/logrotate/status || true

echo
echo "--- 5. Duplicate rotation definitions ---"
grep -RInE \
  '/var/log/(syslog|auth.log)' \
  /etc/logrotate.conf \
  /etc/logrotate.d \
  2>/dev/null || true

echo
echo "LOGROTATE_EXECUTED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "STATE_FILE_MODIFIED=NO"
echo "CONFIGURATION_MODIFIED=NO"
