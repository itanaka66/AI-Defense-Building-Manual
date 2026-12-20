# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.7 Counting by Severity
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 1 in this part

pct exec 109 -- bash -c '
LOG=/var/log/postgresql/postgresql-17-main.log

echo "===== LOG EVENT COUNTS ====="
for level in PANIC FATAL ERROR WARNING LOG STATEMENT; do
    count=$(grep -cE " ${level}:" "$LOG" 2>/dev/null || true)
    printf "%-12s %s\n" "$level" "$count"
done
'
