# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 7: Adding Monitoring of security-core
# Section: 7.1 Checking and Installing
# Run on: security-core VM 220 (root)
# Script 3 of chapter 7 in this part

systemctl mask --runtime prometheus-node-exporter.service

apt-get install -y prometheus-node-exporter
