pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -P pager=off -c "
SELECT
    rolname,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolcanlogin
FROM pg_roles
WHERE rolname = '\''wazuh_collector'\'';
"
'
