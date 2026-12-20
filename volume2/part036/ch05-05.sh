# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 5: WAL and Checkpoints
# Section: 5.4 WAL Files
# Run on: postgresql
# Script 5 of chapter 5 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    pg_size_pretty(COALESCE(SUM(size), 0)::bigint) AS wal_directory_size,
    COUNT(*) AS wal_file_count,
    pg_size_pretty(
        COALESCE(MAX(size), 0)::bigint
    ) AS largest_file
FROM pg_ls_waldir();
"
