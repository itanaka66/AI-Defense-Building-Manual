# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 4: Log Destinations and Permissions
# Section: 4.3 syslog
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== VM230: SYSLOG FORWARDING AUDIT ====="

echo
echo "--- 1. Syslog services ---"
systemctl is-active rsyslog.service 2>/dev/null || true
systemctl is-active syslog-ng.service 2>/dev/null || true

echo
echo "--- 2. Syslog listeners ---"
ss -lntup | grep -E ':(514|601|6514)\b' || true

echo
echo "--- 3. Syslog configuration files ---"
find /etc/rsyslog.d /etc/syslog-ng \
  -maxdepth 2 -type f -printf '%M %u:%g %p\n' \
  2>/dev/null || true

echo
echo "--- 4. Syslog spool and log directories ---"
stat -c '%A %U:%G %n' \
  /var/log/syslog /var/log/auth.log \
  /var/spool/rsyslog /var/log 2>/dev/null || true

echo
echo "--- 5. Syslog-related processes ---"
ps -eo user,group,pid,args |
  grep -E '[r]syslogd|[s]yslog-ng'

echo
echo "READ_ONLY=YES"
echo "LOG_CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
