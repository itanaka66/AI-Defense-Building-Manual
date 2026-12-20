# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 2: Recording the User IP in a Diagnostic Log
# Section: 2.1 Saving the Current Settings
# Run on: PVE host
# Script 1 of chapter 2 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: preserve related settings before adding the NPM diagnostic settings
# Change: create a backup directory and copies in /root
pct exec 401 -- sh -lc 'set -eu; d="/root/npm-diagnostic-backup-$(date +%Y%m%d-%H%M%S)"; mkdir -m 700 "$d"; cp -a /etc/nginx/conf.d/nginx.conf "$d/" 2>/dev/null || true; cp -a /etc/nginx/nginx.conf "$d/" 2>/dev/null || true; cp -a /data/nginx/proxy_host/5.conf /data/nginx/proxy_host/6.conf "$d/"; printf "BACKUP_DIR=%s\n" "$d"; ls -la "$d"'
