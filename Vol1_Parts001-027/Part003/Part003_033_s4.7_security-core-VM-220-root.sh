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
