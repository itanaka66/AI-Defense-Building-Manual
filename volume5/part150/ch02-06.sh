# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 2: Recording the User IP in a Diagnostic Log
# Section: 2.4 Confirming That the Diagnostic Log Is Written
# Run on: PVE host
# Script 6 of chapter 2 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: record the current line counts of the diagnostic log and the normal log
# Changes: none (read-only)
pct exec 401 -- sh -lc 'printf "diagnostic_lines="; wc -l < /data/logs/ai-defense-realip-diagnostic.log; printf "host5_lines="; wc -l < /data/logs/proxy-host-5_access.log; printf "host6_lines="; wc -l < /data/logs/proxy-host-6_access.log'
