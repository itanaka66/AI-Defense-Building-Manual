# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 11: Checking Operation with Real Alerts
# Section: 11.6 Final Check of Stored Fields and Privileges
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 11 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d security_workbench -c "
SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'incident'
  AND table_name = 'alert_events'
ORDER BY ordinal_position;
"
