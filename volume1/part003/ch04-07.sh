# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.4 Validating the Syntax and Reloading
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 4 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -c "
SELECT pg_reload_conf();
"

echo
echo "===== POSTGRESQL SERVICE STATUS ====="
systemctl is-active postgresql
'
