echo "===== 1. DIAGNOSTIC PROCESS STATUS ====="
ps -p 221957,221959,221960,221963,221966 \
  -o pid,ppid,user,stat,comm 2>/dev/null || true

echo
echo "===== 2. API PORT STATUS ====="
ss -lntp | grep ':55000[[:space:]]' || echo "PORT 55000 NOT LISTENING"

echo
echo "===== 3. API PID FILE METADATA ====="
find /var/ossec/var/run -maxdepth 1 -type f \
  -name 'wazuh-apid*.pid' \
  -printf '%f owner=%u:%g mode=%m size=%s\n' |
sort

echo
echo "===== 4. WAZUH MANAGER STATUS ====="
systemctl show wazuh-manager \
  -p ActiveState -p SubState -p MainPID -p Result -p NRestarts

echo
echo "===== CHECK COMPLETE ====="
