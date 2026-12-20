# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 18 of chapter 8 in this part

pct exec 109 -- bash -c '
set -e

echo "===== CREATE TEST CONNECTION ====="
runuser -u postgres -- psql -X -d postgres -v ON_ERROR_STOP=1 -c "SELECT 1;"

echo
echo "===== RECENT CONNECTION LOG ====="
grep -E "connection received:|connection authenticated:" \
  /var/log/postgresql/postgresql-17-main.log \
  | tail -n 10
'
