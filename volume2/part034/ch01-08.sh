# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 34 — Chapter 1: Investigating the Current State
# Section: 1.4 Existing Monitoring Tools
# Run on: VM 220
# Script 8 of chapter 1 in this part

echo "===== NODE EXPORTER PROCESS ARGUMENTS ====="
ps -ww -p 806 -o pid=,user=,args=

echo "===== TEXTFILE COLLECTOR METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E '^node_scrape_collector_success\{collector="textfile"\}|^node_textfile_mtime_seconds'

echo "===== NODE EXPORTER VERSION ====="
/usr/bin/prometheus-node-exporter --version
