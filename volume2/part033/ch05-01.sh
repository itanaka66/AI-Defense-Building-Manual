# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 5: Alert Rules
# Section: 5.1 Checks Before Creating
# Run on: pve
# Script 1 of chapter 5 in this part

pct exec 103 -- bash -lc '
echo "===== PROMETHEUS VERSION ====="
prometheus --version
echo "===== GLOBAL CONFIG ====="
sed -n "1,24p" /etc/prometheus/prometheus.yml
echo "===== RULE DIRECTORY ====="
ls -ld /etc/prometheus /etc/prometheus/rules 2>&1
echo "===== TARGET TEXTFILE METRICS ====="
curl -fsS http://192.168.0.220:9100/metrics \
  | grep -E "^node_textfile_mtime_seconds|^wazuh_collector_"
echo "===== RULE FILE COLLISION ====="
ls -l /etc/prometheus/rules/wazuh-collector-alerts.yml 2>&1
'
