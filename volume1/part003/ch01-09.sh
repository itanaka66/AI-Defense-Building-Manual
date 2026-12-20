# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 1: Preparing the Target Database
# Section: 1.6 Granting Connection and Schema Usage Privileges
# Run on: the Proxmox host (root@pve)
# Script 9 of chapter 1 in this part

pct exec 109 -- bash -c '
set -e

runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 \
  -d security_workbench <<'"'"'SQL'"'"'
GRANT CONNECT ON DATABASE security_workbench TO wazuh_collector;
GRANT USAGE ON SCHEMA incident TO wazuh_collector;
SQL

echo
echo "===== VERIFY PRIVILEGES ====="

runuser -u postgres -- psql -X -d security_workbench -P pager=off -c "
SELECT
    has_database_privilege(
        '\''wazuh_collector'\'',
        '\''security_workbench'\'',
        '\''CONNECT'\''
    ) AS can_connect,
    has_schema_privilege(
        '\''wazuh_collector'\'',
        '\''incident'\'',
        '\''USAGE'\''
    ) AS can_use_incident_schema,
    has_schema_privilege(
        '\''wazuh_collector'\'',
        '\''incident'\'',
        '\''CREATE'\''
    ) AS can_create_objects;
"
'
