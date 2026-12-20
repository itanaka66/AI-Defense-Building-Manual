# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 1: Investigating the PostgreSQL Logs
# Section: 1.6 Checking the Effective Settings
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 1 in this part

pct exec 109 -- sudo -u postgres psql -X -At -c "
SELECT name || '=' || setting
FROM pg_settings
WHERE name IN (
  'logging_collector',
  'log_destination',
  'log_statement',
  'log_min_messages',
  'log_min_error_statement',
  'log_line_prefix',
  'log_connections',
  'log_disconnections',
  'log_directory',
  'log_filename'
)
ORDER BY name;
"
