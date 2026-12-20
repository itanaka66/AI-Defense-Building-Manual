# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 150 — Chapter 2: Recording the User IP in a Diagnostic Log
# Section: 2.4 Confirming That the Diagnostic Log Is Written
# Run on: PVE host
# Script 5 of chapter 2 in this part

# Run on: Proxmox VE host pve
# Run as: root
# Purpose: send a GET for Host 5 to NPM itself and verify the diagnostic log output
# Change: none (HTTP GET and log check only)
pct exec 401 -- sh -lc 'curl -k -sS --max-time 15 --resolve novel.easywrider.com:443:127.0.0.1 -o /dev/null -w "HTTP_STATUS=%{http_code}\n" https://novel.easywrider.com/; echo "=== DIAGNOSTIC LOG ==="; tail -n 5 /data/logs/ai-defense-realip-diagnostic.log; echo "=== SIZE ==="; wc -c /data/logs/ai-defense-realip-diagnostic.log'
