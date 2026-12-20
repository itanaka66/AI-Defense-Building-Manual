# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.3 Checking the PostgreSQL Settings
# Run on: the Proxmox host (root@pve)
# Script 3 of chapter 7 in this part

pct exec 109 -- runuser -u postgres -- \
  psql -X -d postgres -P pager=off -c "
SELECT
  name,
  setting,
  context,
  source
FROM pg_settings
WHERE name IN (
  'log_connections',
  'log_line_prefix',
  'log_hostname',
  'logging_collector',
  'log_destination'
)
ORDER BY name;
"
