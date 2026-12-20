# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 1 — Chapter 15: Installing on LXC 105 (lxc-grafana)
# Section: 15.2 Adding Memory
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 15 in this part

echo "===== MEMORY CONFIG ====="
pct config 105 | grep -E '^(memory|swap|cores):'

echo "===== CONTAINER MEMORY ====="
pct exec 105 -- free -h

echo "===== GRAFANA SERVICE ====="
pct exec 105 -- systemctl is-active grafana-server
