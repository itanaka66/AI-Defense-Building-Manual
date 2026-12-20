# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 6: Initial OS Setup
# Section: 6.3 Adding a Fixed IP to the Internal LAN (enp6s19)
# Run on: security-core VM 220 (root)
# Script 6 of chapter 6 in this part

cp /etc/netplan/50-cloud-init.yaml \
   /etc/netplan/50-cloud-init.yaml.bak
