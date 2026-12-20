# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 5: Checking the Restored PostgreSQL
# Section: 5.4 Roles and Permissions
# Run on: pve
# Script 4 of chapter 5 in this part

echo "===== ROLE INVENTORY (NO PASSWORD DATA) ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT rolname, rolsuper, rolinherit, rolcreaterole,
          rolcreatedb, rolcanlogin, rolreplication, rolbypassrls
   FROM pg_roles
   ORDER BY rolname;"

echo
echo "===== WAZUH_COLLECTOR ROLE ATTRIBUTES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT rolname, rolsuper, rolinherit, rolcreaterole,
          rolcreatedb, rolcanlogin, rolreplication, rolbypassrls
   FROM pg_roles
   WHERE rolname = 'wazuh_collector';"

echo
echo "===== WAZUH_COLLECTOR ROLE MEMBERSHIPS ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT parent.rolname AS granted_role
   FROM pg_auth_members m
   JOIN pg_roles parent ON parent.oid = m.roleid
   JOIN pg_roles member ON member.oid = m.member
   WHERE member.rolname = 'wazuh_collector';"

echo
echo "===== WAZUH_COLLECTOR TABLE PRIVILEGES ====="
pct exec 310 -- bash -lc '
while IFS= read -r db; do
  [ -n "$db" ] || continue
  echo "--- $db ---"
  runuser -u postgres -- psql -X -d "$db" -P pager=off -c \
    "SELECT table_schema, table_name, privilege_type
     FROM information_schema.role_table_grants
     WHERE grantee = '\''wazuh_collector'\''
     ORDER BY table_schema, table_name, privilege_type;"
done < <(
  runuser -u postgres -- psql -X -d postgres -Atqc \
    "SELECT datname FROM pg_database WHERE datallowconn AND NOT datistemplate ORDER BY datname"
)
'

echo
echo "===== WAZUH_COLLECTOR DATABASE CONNECT PRIVILEGES ====="
pct exec 310 -- runuser -u postgres -- psql -X -d postgres -P pager=off -c \
  "SELECT datname,
          has_database_privilege('wazuh_collector', datname, 'CONNECT') AS can_connect
   FROM pg_database
   WHERE datallowconn AND NOT datistemplate
   ORDER BY datname;"
