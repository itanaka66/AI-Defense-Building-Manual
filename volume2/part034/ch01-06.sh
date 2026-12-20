# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 1: Investigating the Current State
# Section: 1.4 Existing Monitoring Tools
# Run on: VM 220
# Script 6 of chapter 1 in this part

echo "===== EXISTING METRICS SCRIPT ====="
sed -n '1,240p' /usr/local/sbin/wazuh-collector-metrics.py

echo "===== NODE EXPORTER STARTUP ====="
systemctl show prometheus-node-exporter -p ExecStart

echo "===== NODE EXPORTER UNIT ====="
systemctl cat prometheus-node-exporter
