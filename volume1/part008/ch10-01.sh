# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 10: Adding Monitoring of Grafana (LXC 105) Itself
# Section: 10.1 Installing and Starting
# Run on: LXC 103 lxc-prometheus (root)
# Script 1 of chapter 10 in this part

systemctl mask --runtime prometheus-node-exporter.service

apt-get install -y prometheus-node-exporter
