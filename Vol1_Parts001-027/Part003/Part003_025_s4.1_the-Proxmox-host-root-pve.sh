pct exec 109 -- bash -c '
echo "===== HBA NETWORK MASKS ====="
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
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
WHERE type = '\''host'\''
ORDER BY line_number;
"

echo
echo "===== CURRENT HBA FILE ====="
nl -ba /etc/postgresql/17/main/pg_hba.conf
'
