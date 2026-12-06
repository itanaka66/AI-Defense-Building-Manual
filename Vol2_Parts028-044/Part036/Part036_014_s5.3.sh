sudo -u postgres psql -X -d security_workbench -P pager=off -c "
SELECT
    stats_reset,
    num_timed AS scheduled_checkpoints,
    num_requested AS requested_checkpoints,
    restartpoints_timed,
    restartpoints_req,
    restartpoints_done,
    ROUND(write_time::numeric, 2) AS write_time_ms,
    ROUND(sync_time::numeric, 2) AS sync_time_ms,
    buffers_written,
    pg_size_pretty(
        (buffers_written * current_setting('block_size')::bigint)
    ) AS checkpoint_write_volume
FROM pg_stat_checkpointer;
"
