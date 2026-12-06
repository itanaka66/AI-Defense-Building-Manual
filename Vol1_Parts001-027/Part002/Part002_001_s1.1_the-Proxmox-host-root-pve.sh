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
