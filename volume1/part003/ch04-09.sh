# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.6 Checking Reachability Without a Password
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 4 in this part

qm guest exec 220 -- bash -c '
export PGHOST=postgresql.neomedia.mydns.jp
export PGHOSTADDR=192.168.0.151
export PGPORT=5432
export PGDATABASE=security_workbench
export PGUSER=wazuh_collector
export PGSSLMODE=verify-full
export PGSSLROOTCERT=/etc/ssl/certs/postgresql-server-ca.pem

echo "===== TLS VERIFIED CONNECTION TEST ====="

psql -X -w -c "SELECT 1;" 2>&1 || true
'
