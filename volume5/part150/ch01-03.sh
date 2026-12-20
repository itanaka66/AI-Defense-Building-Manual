# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 1: NPM Logs and the IP Restoration Settings
# Section: 1.3 The Settings Actually in Effect
# Run on: PVE host
# Script 3 of chapter 1 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: check client IP restoration and log format in NPM's effective Nginx configuration
# Change: none (settings display only)
pct exec 401 -- sh -lc 'nginx -T 2>&1 | grep -nEi -C 3 "real_ip_header|real_ip_recursive|set_real_ip_from|CF-Connecting-IP|X-Forwarded-For|X-Real-IP|log_format|proxy_protocol" | head -n 180'
