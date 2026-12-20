# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 5: Forwarding to VictoriaMetrics (Remote Write)
# Section: 5.2 Adding the Forwarding Settings
# Run on: LXC 103 lxc-prometheus (root)
# Script 4 of chapter 5 in this part

echo "=== GLOBAL CONFIG ==="
sed -n '1,12p' /etc/prometheus/prometheus.yml

echo
echo "=== REMOTE WRITE CONFIG ==="
tail -n 12 /etc/prometheus/prometheus.yml

echo
echo "=== FINAL VALIDATION ==="
promtool check config /etc/prometheus/prometheus.yml
