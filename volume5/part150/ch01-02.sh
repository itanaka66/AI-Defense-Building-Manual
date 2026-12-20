# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 1: NPM Logs and the IP Restoration Settings
# Section: 1.2 IP Restoration Settings
# Run on: PVE host
# Script 2 of chapter 1 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: check the Cloudflare source IP restoration settings of Nginx on LXC401 and the IPs in the logs
# Changes: none (read-only)
pct exec 401 -- sh -lc '
echo "=== REAL IP CONFIG ==="
grep -RInE "real_ip_header|set_real_ip_from|real_ip_recursive|log_format|access_log" /etc/nginx /data/nginx 2>/dev/null | head -n 80
echo "=== PROXY HOST 5 SOURCE IP COUNTS ==="
awk "{print \$1}" /data/logs/proxy-host-5_access.log | sort | uniq -c | sort -nr | head -n 10
echo "=== PROXY HOST 6 SOURCE IP COUNTS ==="
awk "{print \$1}" /data/logs/proxy-host-6_access.log | sort | uniq -c | sort -nr | head -n 10
'
