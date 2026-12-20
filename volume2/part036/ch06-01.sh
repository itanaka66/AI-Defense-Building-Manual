# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 6: Looking for Backups
# Section: 6.1 Archiving and the Data Location
# Run on: postgresql
# Script 1 of chapter 6 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'data_directory',
    'archive_mode',
    'archive_command',
    'archive_timeout',
    'wal_level'
)
ORDER BY name;
"
