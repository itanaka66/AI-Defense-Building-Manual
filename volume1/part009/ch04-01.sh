# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 4: Ingesting the 19th and Returning to Normal Collection
# Section: 4.1 Ingestion
# Run on: security-core VM 220 (root)
# Script 1 of chapter 4 in this part

runuser -u wazuh-collector -- python3 - <<'PY'
import gzip
import logging
import os
import sys

sys.path.insert(0, "/usr/local/lib/wazuh-collector")
import collector

archive = "/var/ossec/logs/alerts/2026/Nov/ossec-alerts-19.json.gz"
expected_lines = 9039

# Save the file identity before processing
archive_inode_before = os.stat(archive).st_ino
current_inode_before = os.stat(collector.ALERT_FILE).st_ino

logging.disable(logging.CRITICAL)

processed = 0

try:
    with collector.psycopg.connect(**collector.DB_CONFIG) as conn:
        with gzip.open(archive, "rt", encoding="utf-8") as f:
            for line in f:
                collector.process_line(conn, line)
                processed += 1

    print(f"archive_lines_processed={processed}")

    if processed != expected_lines:
        raise RuntimeError("Unexpected archive line count; state not advanced")

    # Check that the file was not rotated during processing
    archive_inode_after = os.stat(archive).st_ino
    current_inode_after = os.stat(collector.ALERT_FILE).st_ino

    if archive_inode_after != archive_inode_before:
        raise RuntimeError("Archive inode changed; state not advanced")

    if current_inode_after != current_inode_before:
        raise RuntimeError("Current alert inode changed; state not advanced")

    # Only after all records are processed, start normal collection from the head of the current log
    collector.save_state(current_inode_after, 0)

    print("database_replay=COMPLETED")
    print("state_update=COMPLETED")
    print(f"current_alert_inode={current_inode_after}")
    print("recovery_result=SUCCESS")

except Exception as exc:
    print("recovery_result=FAILED")
    print("error_type=" + type(exc).__name__)
    print("state_update=NOT_CONFIRMED")
    raise
PY
