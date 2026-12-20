# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 4 — Chapter 1: Auditing the Running Collector
# Section: 1.4 Checking the Read Position and Running State
# Run on: security-core VM 220 (root)
# Script 10 of chapter 1 in this part

echo "===== COLLECTOR SERVICE ====="
systemctl show wazuh-collector.service \
  -p ActiveState \
  -p SubState \
  -p MainPID \
  -p NRestarts \
  -p MemoryCurrent \
  -p CPUUsageNSec

echo
echo "===== RECENT COLLECTOR LOG ====="
journalctl -u wazuh-collector.service \
  -n 15 --no-pager -o cat
