# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 14: Installing on LXC 103 (lxc-prometheus)
# Section: 14.1 Checking the Container
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 14 in this part

echo "===== LXC103 CONFIG ====="
pct config 103

echo "===== LXC103 OS ====="
pct exec 103 -- cat /etc/os-release

echo "===== LXC103 MEMORY ====="
pct exec 103 -- free -h
