# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.1 Checking the Current Rules and Their Scope
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 4 in this part

pct exec 109 -- bash -c '
echo "===== HBA NETWORK MASKS ====="
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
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
WHERE type = '\''host'\''
ORDER BY line_number;
"

echo
echo "===== CURRENT HBA FILE ====="
nl -ba /etc/postgresql/17/main/pg_hba.conf
'
