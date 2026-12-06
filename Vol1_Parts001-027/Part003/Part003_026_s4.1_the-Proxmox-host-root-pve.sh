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
