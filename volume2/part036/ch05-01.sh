# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 5: WAL and Checkpoints
# Section: 5.1 Replication Slots
# Run on: postgresql
# Script 1 of chapter 5 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    slot_name,
    slot_type,
    active,
    restart_lsn,
    CASE
        WHEN restart_lsn IS NOT NULL
        THEN pg_size_pretty(
            pg_wal_lsn_diff(pg_current_wal_lsn(), restart_lsn)::bigint
        )
        ELSE NULL
    END AS retained_wal
FROM pg_replication_slots;

SELECT
    COUNT(*) AS replication_slot_count
FROM pg_replication_slots;
"
