# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.1 Installation
# Run on: LXC 109 postgresql (root)
# Script 3 of chapter 8 in this part

echo "=== CURRENT CONFIG ==="
cat /etc/default/prometheus-node-exporter

echo
echo "=== SERVICE MASK ==="
systemctl is-enabled prometheus-node-exporter.service || true
