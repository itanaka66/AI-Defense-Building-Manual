# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 3: Installing Node Exporter on the Proxmox Host
# Section: 3.3 Limiting the Listen Address and Starting
# Run on: Proxmox host pve (root)
# Script 7 of chapter 3 in this part

echo "=== SERVICE STATUS ==="
systemctl status prometheus-node-exporter.service --no-pager -l

echo
echo "=== LISTEN SOCKET ==="
ss -lntp | grep ':9100'

echo
echo "=== METRICS TEST ==="
curl -fsS http://192.168.0.240:9100/metrics | head -n 15
