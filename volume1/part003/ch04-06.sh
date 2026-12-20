# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.4 Validating the Syntax and Reloading
# Run on: the Proxmox host (root@pve)
# Script 6 of chapter 4 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT
    line_number,
    type,
    database,
    user_name,
    address,
    auth_method,
    error
FROM pg_hba_file_rules
WHERE line_number <= 10
ORDER BY line_number;
"

echo
echo "===== HBA PARSER ERRORS ====="
runuser -u postgres -- psql -X -d postgres -Atc "
SELECT count(*)
FROM pg_hba_file_rules
WHERE error IS NOT NULL;
"
'
