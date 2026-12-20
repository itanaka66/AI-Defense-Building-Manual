# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.6 Final Check of Stored Fields and Privileges
# Run on: the Proxmox host (root@pve)
# Script 11 of chapter 11 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    has_table_privilege(
        'wazuh_collector',
        'incident.alert_events',
        'INSERT'
    ) AS can_insert,
    has_table_privilege(
        'wazuh_collector',
        'incident.alert_events',
        'SELECT'
    ) AS can_select,
    has_table_privilege(
        'wazuh_collector',
        'incident.alert_events',
        'UPDATE'
    ) AS can_update,
    has_table_privilege(
        'wazuh_collector',
        'incident.alert_events',
        'DELETE'
    ) AS can_delete;
"
