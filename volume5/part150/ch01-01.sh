# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 1: NPM Logs and the IP Restoration Settings
# Section: 1.1 Where the Logs Are
# Run on: PVE host
# Script 1 of chapter 1 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: check where Nginx Proxy Manager logs are stored inside LXC401
# Changes: none (read-only)
pct exec 401 -- sh -lc 'echo "=== /data/logs ==="; ls -lah /data/logs/ 2>&1; echo "=== LOG DIRECTORIES ==="; find / -maxdepth 4 -type d \( -name logs -o -name log \) 2>/dev/null | head -n 40'
