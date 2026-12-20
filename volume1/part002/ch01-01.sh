# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.1 Checking the Log Settings and Configuration Files
# Run on: the Proxmox host (root@pve)
# Script 1 of chapter 1 in this part

pct exec 109 -- bash -c '
echo "===== POSTGRESQL LOG SETTINGS ====="
runuser -u postgres -- psql -X -At -c "
SHOW log_destination;
SHOW logging_collector;
SHOW log_directory;
SHOW log_filename;
SHOW log_rotation_age;
SHOW log_rotation_size;
"

echo "===== POSTGRESQL CONFIG FILES ====="
ls -lh /etc/postgresql/17/main/postgresql.conf \
       /etc/postgresql/17/main/pg_hba.conf \
       /etc/postgresql/17/main/pg_ident.conf

echo "===== POSTGRESQL LOG DIRECTORIES ====="
ls -ld /var/log/postgresql /var/lib/postgresql/17/main/log 2>/dev/null || true
'
