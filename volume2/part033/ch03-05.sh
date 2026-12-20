# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 3: Running It Every 15 Seconds
# Section: 3.4 Visible from Node Exporter?
# Run on: VM 220
# Script 5 of chapter 3 in this part

echo "===== TIMER SCHEDULE ====="
systemctl list-timers --all wazuh-collector-metrics.timer --no-pager
echo "===== NODE EXPORTER METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^wazuh_collector_|^node_scrape_collector_success\{collector="textfile"\}'
echo "===== METRICS FILE TIME ====="
stat -c '%y %A %U:%G %n' /var/lib/prometheus/node-exporter/wazuh_collector.prom
