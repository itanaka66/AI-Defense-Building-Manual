# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 2: Checking the Network and TLS
# Section: 2.1 Checking the Listen Settings and Access Rules
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 2 in this part

pct exec 109 -- bash -c '
echo "===== PG_HBA FILE ====="
nl -ba /etc/postgresql/17/main/pg_hba.conf

echo
echo "===== PARSED HBA RULES ====="
runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    line_number,
    type,
    database,
    user_name,
    address,
    netmask,
    auth_method,
    error
FROM pg_hba_file_rules
ORDER BY line_number;
"
'
