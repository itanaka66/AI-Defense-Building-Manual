echo "===== VM230: SYSLOG READER AND ROUTING AUDIT ====="

echo
echo "--- 1. adm group members ---"
getent group adm

echo
echo "--- 2. syslog group members ---"
getent group syslog

echo
echo "--- 3. AI Defense account groups ---"
id ai-defense

echo
echo "--- 4. rsyslog routing configuration ---"
sed -n '1,240p' /etc/rsyslog.d/50-default.conf
sed -n '1,160p' /etc/rsyslog.d/21-cloudinit.conf
sed -n '1,160p' /etc/rsyslog.d/20-ufw.conf

echo
echo "--- 5. Logrotate configuration ---"
grep -RInE \
  'syslog|auth\.log|rotate|size|daily|weekly|monthly|compress|create' \
  /etc/logrotate.conf /etc/logrotate.d/rsyslog \
  2>/dev/null || true

echo
echo "READ_ONLY=YES"
echo "LOGS_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
