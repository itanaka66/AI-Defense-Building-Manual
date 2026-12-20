# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 4: A Dedicated Access Rule and Enabling Login
# Section: 4.7 TLS Connection with the Actual Password
# Run on: security-core VM 220 (root)
# Script 10 of chapter 4 in this part

export PGHOST=postgresql.neomedia.mydns.jp
export PGHOSTADDR=192.168.0.151
export PGPORT=5432
export PGDATABASE=security_workbench
export PGUSER=wazuh_collector
export PGSSLMODE=verify-full
export PGSSLROOTCERT=/etc/ssl/certs/postgresql-server-ca.pem

psql -X -W -v ON_ERROR_STOP=1 -c "
SELECT
    current_user,
    current_database(),
    s.ssl,
    s.version,
    s.cipher
FROM pg_stat_ssl s
WHERE s.pid = pg_backend_pid();
"
