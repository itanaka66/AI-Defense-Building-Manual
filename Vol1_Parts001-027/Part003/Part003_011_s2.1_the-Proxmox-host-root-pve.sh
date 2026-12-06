pct exec 109 -- bash -c '
echo "===== PG_HBA FILE ====="
nl -ba /etc/postgresql/17/main/pg_hba.conf

echo
echo "===== PARSED HBA RULES ====="
runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    line_number,
    type,
    database,
    user_name,
    address,
    netmask,
    auth_method,
    error
FROM pg_hba_file_rules
ORDER BY line_number;
"
'
