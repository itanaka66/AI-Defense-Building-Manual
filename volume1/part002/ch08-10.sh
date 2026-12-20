# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.6 Enabling log_connections
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 8 in this part

pct exec 109 -- bash -c '
echo "===== POSTGRESQL CONNECTION LOG SETTINGS ====="
runuser -u postgres -- psql -X -d postgres -P pager=off -c "
SELECT name, setting, context, source, pending_restart
FROM pg_settings
WHERE name IN (
  '\''log_connections'\'',
  '\''log_disconnections'\'',
  '\''log_line_prefix'\'',
  '\''logging_collector'\''
)
ORDER BY name;
"
'
