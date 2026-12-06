pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    schemaname AS schema,
    tablename AS table,
    tableowner AS owner
FROM pg_tables
WHERE schemaname NOT IN (
    '\''pg_catalog'\'',
    '\''information_schema'\''
)
ORDER BY schemaname, tablename;
"
'
