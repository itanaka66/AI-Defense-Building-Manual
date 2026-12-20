# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 1: Investigating the Existing Monitoring
# Section: 1.2 Listening Ports
# Run on: VM 220
# Script 2 of chapter 1 in this part

echo "===== NODE EXPORTER ====="
systemctl status prometheus-node-exporter.service --no-pager -l

echo "===== AI DEFENSE RELAY ====="
systemctl status ai-defense-relay.service --no-pager -l

echo "===== LISTENING PORTS ====="
ss -lntp | grep -E ':(9100|9200|5601|8000|9090|9187)\b' || true
