# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.1 Installing and Starting
# Run on: LXC 103 lxc-prometheus (root)
# Script 2 of chapter 10 in this part

cat > /etc/default/prometheus-node-exporter <<'EOF'
ARGS="--web.listen-address=192.168.0.199:9100"
EOF

echo "=== CONFIGURATION ==="
cat /etc/default/prometheus-node-exporter

echo
echo "=== REMOVE RUNTIME MASK ==="
systemctl unmask --runtime prometheus-node-exporter.service

echo
echo "=== ENABLE AND START ==="
systemctl enable --now prometheus-node-exporter.service
