sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    pg_size_pretty(COALESCE(SUM(size), 0)::bigint) AS wal_directory_size,
    COUNT(*) AS wal_file_count,
    pg_size_pretty(
        COALESCE(MAX(size), 0)::bigint
    ) AS largest_file
FROM pg_ls_waldir();
"
