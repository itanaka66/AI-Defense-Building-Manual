# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 37 — Chapter 5: Restoring to LXC 110 and Testing
# Section: 5.4 Starting It and Checking PostgreSQL
# Run on: pve
# Script 8 of chapter 5 in this part

echo "===== POSTGRESQL SERVICE STATUS ====="
pct exec 110 -- systemctl is-active postgresql@17-main

echo "===== POSTGRESQL CLUSTER STATUS ====="
pct exec 110 -- pg_lsclusters

echo "===== POSTGRESQL PROCESS ====="
pct exec 110 -- pgrep -a postgres
