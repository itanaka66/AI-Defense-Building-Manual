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
WHERE line_number <= 10
ORDER BY line_number;
"

echo
echo "===== HBA PARSER ERRORS ====="
runuser -u postgres -- psql -X -d postgres -Atc "
SELECT count(*)
FROM pg_hba_file_rules
WHERE error IS NOT NULL;
"
'
