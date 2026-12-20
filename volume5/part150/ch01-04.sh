# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 1: NPM Logs and the IP Restoration Settings
# Section: 1.4 Sources Recorded in the Logs
# Run on: PVE host
# Script 4 of chapter 1 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: check the distribution of client IPs recorded by NPM Proxy Hosts 5 and 6
# Change: none (log reading only)
pct exec 401 -- sh -lc 'for f in /data/logs/proxy-host-5_access.log /data/logs/proxy-host-6_access.log; do echo "=== $f ==="; grep -oE "\[Client [^]]+\]" "$f" | sort | uniq -c | sort -nr | head -n 20; done'
