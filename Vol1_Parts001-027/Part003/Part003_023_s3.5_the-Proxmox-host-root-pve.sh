qm guest exec 220 -- bash -c '
export PGHOST=postgresql.neomedia.mydns.jp
export PGHOSTADDR=192.168.0.151
export PGPORT=5432
export PGDATABASE=security_workbench
export PGUSER=wazuh_collector
export PGSSLMODE=verify-full
export PGSSLROOTCERT=/etc/ssl/certs/postgresql-server-ca.pem

echo "===== CONNECTION PARAMETERS ====="
printf "PGHOST=%s\n" "$PGHOST"
printf "PGHOSTADDR=%s\n" "$PGHOSTADDR"
printf "PGPORT=%s\n" "$PGPORT"
printf "PGDATABASE=%s\n" "$PGDATABASE"
printf "PGUSER=%s\n" "$PGUSER"
printf "PGSSLMODE=%s\n" "$PGSSLMODE"
printf "PGSSLROOTCERT=%s\n" "$PGSSLROOTCERT"

echo
echo "===== CERTIFICATE VALIDATION ====="
openssl verify \
  -CAfile "$PGSSLROOTCERT" \
  "$PGSSLROOTCERT"
'
