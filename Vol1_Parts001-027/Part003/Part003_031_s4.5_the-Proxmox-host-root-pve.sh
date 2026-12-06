pct exec 109 -- bash -c '
set -e

runuser -u postgres -- psql -X -d security_workbench -c "
ALTER ROLE wazuh_collector LOGIN;
"

echo
echo "===== ROLE SECURITY CHECK ====="

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    rolname,
    rolcanlogin,
    rolsuper,
    rolcreatedb,
    rolcreaterole,
    rolreplication,
    rolbypassrls
FROM pg_roles
WHERE rolname = '\''wazuh_collector'\'';
"
'
