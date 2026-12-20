# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 45 — Chapter 2: Finding Where the Configuration File Is Broken
# Section: 2.3 How Long It Has Been Like This
# Run on: pve
# Script 3 of chapter 2 in this part

echo "===== VM220: WAZUH MANAGER PROCESS TIMESTAMPS ====="
qm guest exec 220 -- bash -lc '
systemctl show wazuh-manager \
  -p ActiveState \
  -p SubState \
  -p ActiveEnterTimestamp \
  -p ExecMainStartTimestamp \
  -p MainPID
'

echo
echo "===== VM220: WAZUH MANAGER CONFIG-RELATED JOURNAL ====="
qm guest exec 220 -- bash -lc '
journalctl -u wazuh-manager --since "2026-11-17 00:00:00" \
  --no-pager -o short-iso 2>/dev/null |
grep -Ei "error|invalid|xml|configuration|config.*fail|started|reload" |
tail -60
'

echo
echo "===== VM220: WAZUH CONFIG FILE TIMESTAMP ====="
qm guest exec 220 -- bash -lc '
stat -c "MODIFIED=%y SIZE=%s" /var/ossec/etc/ossec.conf
'

echo
echo "===== VM220: WAZUH MANAGER PID START ====="
qm guest exec 220 -- bash -lc '
PID=$(systemctl show wazuh-manager -p MainPID --value)
if [ -n "$PID" ] && [ "$PID" != "0" ]; then
    ps -p "$PID" -o pid=,lstart=,comm=
fi
'
