# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.8 Checking with a Real Authentication Failure
# Run on: the Proxmox host (root@pve)
# Script 29 of chapter 8 in this part

pct exec 109 -- bash -c '
set +e

echo "===== BEFORE ====="
date -u
wc -l /var/log/postgresql-wazuh/events.log

echo
echo "===== CONTROLLED AUTH FAILURE ====="
PGPASSWORD="Wazuh-Invalid-Test-Only-2026" \
psql -h 127.0.0.1 -p 5432 -U agent -d agent_memory \
  -c "SELECT 1;" 2>&1

echo
echo "===== RECENT POSTGRESQL LOG ====="
tail -n 12 /var/log/postgresql/postgresql-17-main.log

echo
echo "===== RECENT SANITIZED EVENTS ====="
sleep 2
tail -n 8 /var/log/postgresql-wazuh/events.log
'
