# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 15 of chapter 8 in this part

pct exec 109 -- bash -c '
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT sourcefile, sourceline, name, setting, applied, error
FROM pg_file_settings
WHERE name = '\''log_connections'\''
   OR error IS NOT NULL
ORDER BY sourcefile, sourceline;
"
'
