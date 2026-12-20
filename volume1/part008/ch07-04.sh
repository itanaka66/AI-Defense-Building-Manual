# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.2 Limiting the Listen Address and Starting
# Run on: security-core VM 220 (root)
# Script 4 of chapter 7 in this part

echo "=== CURRENT NODE EXPORTER CONFIG ==="
cat /etc/default/prometheus-node-exporter

echo
echo "=== SET LISTEN ADDRESS ==="
cat > /etc/default/prometheus-node-exporter <<'EOF'
ARGS="--web.listen-address=192.168.0.220:9100"
EOF

echo
echo "=== VERIFY CONFIG ==="
cat /etc/default/prometheus-node-exporter
