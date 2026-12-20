# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 3: Installing Node Exporter on the Proxmox Host
# Section: 3.2 Installation
# Run on: Proxmox host pve (root)
# Script 4 of chapter 3 in this part

echo "=== SERVICE UNIT ==="
systemctl cat prometheus-node-exporter.service

echo
echo "=== DEFAULT CONFIG ==="
if [ -f /etc/default/prometheus-node-exporter ]; then
  cat /etc/default/prometheus-node-exporter
else
  echo "No default config"
fi

echo
echo "=== MASK STATUS ==="
systemctl is-enabled prometheus-node-exporter.service
