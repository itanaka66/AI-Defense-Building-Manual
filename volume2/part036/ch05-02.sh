# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 5: WAL and Checkpoints
# Section: 5.2 WAL and Checkpoint Settings
# Run on: postgresql
# Script 2 of chapter 5 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    name,
    setting,
    unit,
    source
FROM pg_settings
WHERE name IN (
    'wal_level',
    'wal_keep_size',
    'max_wal_size',
    'min_wal_size',
    'checkpoint_timeout',
    'checkpoint_completion_target',
    'archive_mode',
    'archive_timeout',
    'full_page_writes',
    'synchronous_commit'
)
ORDER BY name;
"
