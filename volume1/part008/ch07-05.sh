# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.2 Limiting the Listen Address and Starting
# Run on: security-core VM 220 (root)
# Script 5 of chapter 7 in this part

echo "=== REMOVE RUNTIME MASK ==="
systemctl unmask --runtime prometheus-node-exporter.service

echo
echo "=== VERIFY UNMASK ==="
systemctl is-enabled prometheus-node-exporter.service

echo
echo "=== ENABLE AND START ==="
systemctl enable --now prometheus-node-exporter.service

echo
echo "=== SERVICE STATUS ==="
systemctl is-active prometheus-node-exporter.service

echo
echo "=== LISTEN ADDRESS ==="
ss -lntp | grep ':9100'
