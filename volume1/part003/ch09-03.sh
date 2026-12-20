# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.2 ON CONFLICT and the SELECT Privilege
# Run on: security-core VM 220 (root)
# Script 3 of chapter 9 in this part

sudo -u wazuh-collector python3 - <<'PY'
import psycopg
import uuid
from datetime import datetime, timezone

event_id = "WAZUH-CONFLICT-ROLLBACK-" + uuid.uuid4().hex

try:
    with psycopg.connect(
        host="postgresql.neomedia.mydns.jp",
        hostaddr="192.168.0.151",
        port=5432,
        dbname="security_workbench",
        user="wazuh_collector",
        sslmode="verify-full",
        sslrootcert="/etc/ssl/certs/postgresql-server-ca.pem",
        passfile="/etc/wazuh-collector/.pgpass",
    ) as conn:
        with conn.transaction():
            cursor = conn.execute("""
                INSERT INTO incident.alert_events (
                    event_id,
                    event_timestamp,
                    rule_id,
                    rule_level
                )
                VALUES (%s, %s, %s, %s)
                ON CONFLICT (event_id) DO NOTHING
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

except Exception as error:
    print("Exception type:", type(error).__name__)
    print("SQLSTATE:", getattr(error, "sqlstate", None))
    print("Message:", str(error))
    diag = getattr(error, "diag", None)
    if diag:
        print("Schema:", getattr(diag, "schema_name", None))
        print("Table:", getattr(diag, "table_name", None))
        print("Constraint:", getattr(diag, "constraint_name", None))
PY
