# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 61 — Chapter 4: Log Management as a Whole
# Section: 4.3 logrotate
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== VM230: LOG MANAGEMENT CROSS-SYSTEM AUDIT ====="

echo
echo "--- 1. Global logrotate configuration ---"
sed -n '1,200p' /etc/logrotate.conf

echo
echo "--- 2. Rsyslog rotation configuration ---"
sed -n '1,200p' /etc/logrotate.d/rsyslog

echo
echo "--- 3. Logrotate configuration inventory ---"
find /etc/logrotate.d \
  -maxdepth 1 -type f \
  -printf '%M %u:%g %s %f\n' |
  sort

echo
echo "--- 4. Logrotate timer and service ---"
systemctl show logrotate.timer \
  -p ActiveState -p SubState -p NextElapseUSecRealtime -p LastTriggerUSec

systemctl show logrotate.service \
  -p ActiveState -p SubState -p Result -p ExecMainStatus

echo
echo "--- 5. Logrotate execution history ---"
journalctl -u logrotate.service \
  --no-pager -n 15 -o short-iso

echo
echo "--- 6. Logrotate state file metadata ---"
stat -c '%A %a %U:%G %s %n' /var/lib/logrotate/status

echo
echo "--- 7. Current syslog and auth.log files ---"
find /var/log \
  -maxdepth 1 \
  -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%M %u:%g %s %f\n' |
  sort

echo
echo "--- 8. Filesystem usage ---"
df -h /var/log
df -i /var/log

echo
echo "LOGROTATE_EXECUTED=NO"
echo "CONFIGURATION_MODIFIED=NO"
echo "LOG_FILES_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
