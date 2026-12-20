# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 4: Changing It to Look at PID Files
# Section: 4.4 Visible from Node Exporter?
# Run on: VM 220
# Script 6 of chapter 4 in this part

echo "===== NODE EXPORTER PLATFORM METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^wazuh_(manager|indexer|dashboard|api)_'
