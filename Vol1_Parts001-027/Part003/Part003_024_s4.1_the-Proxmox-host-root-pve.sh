pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT
    line_number,
    type,
    database,
    user_name,
    address,
    auth_method,
    error
FROM pg_hba_file_rules
ORDER BY line_number;
"
'
