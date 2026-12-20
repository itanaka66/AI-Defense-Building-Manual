# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.1 Checking the Current Rules and Their Scope
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 4 in this part

pct exec 109 -- bash -c '
echo "===== HBA FILE ====="
stat -c "%U:%G %a %n" /etc/postgresql/17/main/pg_hba.conf

echo
echo "===== POSTGRESQL CONFIGURATION ====="
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SHOW hba_file;
SHOW config_file;
SHOW ssl;
SHOW password_encryption;
"

echo
echo "===== INCLUDE DIRECTIVES ====="
grep -nE "^[[:space:]]*include" \
  /etc/postgresql/17/main/pg_hba.conf || true
'
