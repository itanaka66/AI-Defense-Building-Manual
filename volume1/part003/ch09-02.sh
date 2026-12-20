# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.2 ON CONFLICT and the SELECT Privilege
# Run on: security-core VM 220 (root)
# Script 2 of chapter 9 in this part

sudo -u wazuh-collector python3 - <<'PY'
import psycopg
import uuid
from datetime import datetime, timezone

import importlib.util

path = "/usr/local/lib/wazuh-collector/collector.py"
spec = importlib.util.spec_from_file_location("collector", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

event_id = "WAZUH-MINIMAL-ROLLBACK-" + uuid.uuid4().hex

try:
    with psycopg.connect(**module.DB_CONFIG) as conn:
        with conn.transaction():
            cursor = conn.execute("""
                INSERT INTO incident.alert_events (
                    event_id,
                    event_timestamp,
                    rule_id,
                    rule_level
                )
                VALUES (%s, %s, %s, %s)
            """, (
                event_id,
                datetime.now(timezone.utc),
                100106,
                12
            ))

            print("INSERT rowcount:", cursor.rowcount)
            raise RuntimeError("INTENTIONAL_ROLLBACK")

except RuntimeError as error:
    if str(error) != "INTENTIONAL_ROLLBACK":
        raise
    print("ROLLBACK: completed")
    print("Test INSERT was not committed")

except Exception as error:
    print("Exception type:", type(error).__name__)
    print("SQLSTATE:", getattr(error, "sqlstate", None))
    print("Message:", str(error))
    diag = getattr(error, "diag", None)
    if diag:
        print("Schema:", getattr(diag, "schema_name", None))
        print("Table:", getattr(diag, "table_name", None))
        print("Column:", getattr(diag, "column_name", None))
PY
