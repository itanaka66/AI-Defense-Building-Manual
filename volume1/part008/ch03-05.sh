# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 3: Installing Node Exporter on the Proxmox Host
# Section: 3.3 Limiting the Listen Address and Starting
# Run on: Proxmox host pve (root)
# Script 5 of chapter 3 in this part

cp -a /etc/default/prometheus-node-exporter \
  /etc/default/prometheus-node-exporter.bak

sed -i \
  's/^ARGS=.*/ARGS="--web.listen-address=192.168.0.240:9100"/' \
  /etc/default/prometheus-node-exporter

echo "=== UPDATED CONFIG ==="
cat /etc/default/prometheus-node-exporter
