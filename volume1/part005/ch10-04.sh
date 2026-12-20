# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 5 — Chapter 10: Redeploying and Checking Operation
# Section: 10.3 Stability After Startup and Keeping Up with Reading
# Run on: security-core VM 220 (root)
# Script 4 of chapter 10 in this part

echo "=== SERVICE RUNTIME ==="
systemctl show wazuh-collector.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p ActiveEnterTimestamp \
  -p ExecMainStartTimestamp

echo
echo "=== PROCESS ==="
ps -p "$(systemctl show -p MainPID --value wazuh-collector.service)" \
  -o pid,etime,%cpu,%mem,stat,cmd

echo
echo "=== LATEST COLLECTOR LOGS ==="
journalctl -u wazuh-collector.service -n 15 --no-pager
