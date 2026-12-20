# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 9: Adding Monitoring of Prometheus (LXC 103) Itself
# Section: 9.1 Installing and Starting
# Run on: LXC 103 lxc-prometheus (root)
# Script 1 of chapter 9 in this part

systemctl mask --runtime prometheus-node-exporter.service

apt-get install -y prometheus-node-exporter
