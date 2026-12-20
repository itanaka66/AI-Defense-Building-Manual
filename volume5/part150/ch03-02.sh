# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 3: Confirming the User IP
# Section: 3.2 The Trusted Source Setting
# Run on: PVE host
# Script 2 of chapter 3 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: check NPM's effective Real IP settings and trusted source CIDRs
# Changes: none (read-only)
pct exec 401 -- sh -lc 'nginx -T 2>&1 | grep -n -E "set_real_ip_from|real_ip_header|real_ip_recursive|CF-Connecting-IP|X-Real-IP|ip_ranges.conf"'
