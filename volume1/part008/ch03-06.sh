# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 3: Installing Node Exporter on the Proxmox Host
# Section: 3.3 Limiting the Listen Address and Starting
# Run on: Proxmox host pve (root)
# Script 6 of chapter 3 in this part

systemctl unmask --runtime prometheus-node-exporter.service
systemctl daemon-reload
systemctl enable --now prometheus-node-exporter.service
