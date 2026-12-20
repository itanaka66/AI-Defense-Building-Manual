# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.8 Checking the Kinds of FATAL
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 1 in this part

pct exec 109 -- bash -c '
LOG=/var/log/postgresql/postgresql-17-main.log

echo "===== FATAL EVENT CLASSIFICATION COUNTS ====="
for pattern in \
  "password authentication failed" \
  "authentication failed" \
  "no pg_hba.conf entry" \
  "role .* does not exist" \
  "database .* does not exist" \
  "too many connections" \
  "SSL"
do
    count=$(grep " FATAL:" "$LOG" | grep -ciE "$pattern" || true)
    printf "%-38s %s\n" "$pattern" "$count"
done
'
