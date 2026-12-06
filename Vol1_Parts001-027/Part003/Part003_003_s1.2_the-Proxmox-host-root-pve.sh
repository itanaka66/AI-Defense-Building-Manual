pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT schema_name, schema_owner
FROM information_schema.schemata
WHERE schema_name NOT IN (
    '\''pg_catalog'\'',
    '\''information_schema'\''
)
ORDER BY schema_name;
"

echo "===== ROLES ====="

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolcanlogin
FROM pg_roles
WHERE rolname IN (
    '\''security_workbench'\'',
    '\''postgres'\''
)
ORDER BY rolname;
"
'
