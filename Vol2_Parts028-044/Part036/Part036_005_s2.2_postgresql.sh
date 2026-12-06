sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    rolname,
    rolsuper AS is_superuser,
    rolinherit AS inherits_roles,
    rolcreaterole AS can_create_roles,
    rolcreatedb AS can_create_databases,
    rolcanlogin AS can_login,
    rolreplication AS can_replicate,
    rolbypassrls AS bypasses_row_security
FROM pg_roles
WHERE rolname = 'wazuh_collector';
"
