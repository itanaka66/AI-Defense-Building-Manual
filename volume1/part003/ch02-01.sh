# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 2: Checking the Network and TLS
# Section: 2.1 Checking the Listen Settings and Access Rules
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 2 in this part

pct exec 109 -- bash -c '
echo "===== POSTGRESQL NETWORK SETTINGS ====="

runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    name,
    setting,
    source,
    pending_restart
FROM pg_settings
WHERE name IN (
    '\''listen_addresses'\'',
    '\''port'\'',
    '\''ssl'\'',
    '\''password_encryption'\'',
    '\''hba_file'\''
)
ORDER BY name;
"

echo
echo "===== LISTENING SOCKETS ====="
ss -lntp | grep ":5432" || true

echo
echo "===== PG_HBA CONFIGURATION ====="
runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    line_number,
    type,
    database,
    user_name,
    address,
    auth_method,
    error
FROM pg_hba_file_rules
ORDER BY line_number;
"
'
