# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 11 of chapter 8 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SHOW config_file;
SELECT name, setting, applied, error, sourcefile, sourceline
FROM pg_file_settings
WHERE name IN ('\''log_connections'\'', '\''log_disconnections'\'')
ORDER BY name, sourceline;
"
'
