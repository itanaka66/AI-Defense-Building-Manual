# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 10: Running It as a systemd Service
# Section: 10.3 Starting It Manually
# Run on: security-core VM 220 (root)
# Script 6 of chapter 10 in this part

sleep 5

echo "===== SERVICE STATUS ====="
systemctl is-active wazuh-collector.service

echo
echo "===== PROCESS ====="
systemctl show wazuh-collector.service \
  -p MainPID -p NRestarts -p ActiveState -p SubState

echo
echo "===== COLLECTOR STATE FILE ====="
if test -f /var/lib/wazuh-collector/state.json; then
    stat -c '%U:%G %a %s bytes %n' \
      /var/lib/wazuh-collector/state.json
else
    echo "STATE FILE NOT CREATED"
fi

echo
echo "===== JOURNAL ====="
journalctl -u wazuh-collector.service -n 30 --no-pager
