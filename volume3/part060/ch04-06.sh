# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 4: Log Destinations and Permissions
# Section: 4.4 Log Permissions After Rotation
# Run on: VM 230
# Script 6 of chapter 4 in this part

echo "===== VM230: ROTATED LOG PERMISSION AUDIT ====="

echo
echo "--- 1. Current and rotated syslog files ---"
find /var/log -maxdepth 1 -type f \
  \( -name 'syslog*' -o -name 'auth.log*' \) \
  -printf '%M %u:%g %s %p\n' | sort

echo
echo "--- 2. Logrotate rsyslog policy ---"
cat /etc/logrotate.d/rsyslog

echo
echo "--- 3. Logrotate timer and service ---"
systemctl status logrotate.timer --no-pager 2>/dev/null || true
systemctl status logrotate.service --no-pager 2>/dev/null || true

echo
echo "--- 4. Logrotate state metadata ---"
stat -c '%A %U:%G %s %n' /var/lib/logrotate/status 2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "ROTATION_TRIGGERED=NO"
echo "SERVICES_RESTARTED=NO"
