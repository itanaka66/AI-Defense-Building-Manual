# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 3: Installing Node Exporter on the Proxmox Host
# Section: 3.2 Installation
# Run on: Proxmox host pve (root)
# Script 2 of chapter 3 in this part

systemctl mask --runtime prometheus-node-exporter.service
