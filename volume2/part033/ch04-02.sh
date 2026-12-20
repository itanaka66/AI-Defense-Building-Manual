# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 33 — Chapter 4: Ingesting into Prometheus
# Section: 4.2 The Collection Settings
# Run on: pve
# Script 2 of chapter 4 in this part

pct exec 103 -- bash -lc '
echo "===== PROMETHEUS SERVICE ====="
systemctl is-active prometheus
echo "===== PROMETHEUS CONFIG ====="
grep -n -B 8 -A 12 "192.168.0.220:9100" /etc/prometheus/prometheus.yml
echo "===== CONFIG VALIDATION ====="
promtool check config /etc/prometheus/prometheus.yml
'
