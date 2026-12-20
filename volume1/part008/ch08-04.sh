# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.2 Limiting the Listen Address and Starting
# Run on: LXC 109 postgresql (root)
# Script 4 of chapter 8 in this part

cat > /etc/default/prometheus-node-exporter <<'EOF'
ARGS="--web.listen-address=192.168.0.151:9100"
EOF

echo "=== CONFIGURATION ==="
cat /etc/default/prometheus-node-exporter

echo
echo "=== REMOVE RUNTIME MASK ==="
systemctl unmask --runtime prometheus-node-exporter.service

echo
echo "=== ENABLE AND START ==="
systemctl enable --now prometheus-node-exporter.service
