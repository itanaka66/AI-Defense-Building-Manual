# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 8: Adding Monitoring of PostgreSQL (LXC 109)
# Section: 8.1 Installation
# Run on: LXC 109 postgresql (root)
# Script 2 of chapter 8 in this part

systemctl mask --runtime prometheus-node-exporter.service

apt-get install -y prometheus-node-exporter
