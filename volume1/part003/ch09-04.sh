# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.3 Checking a Method That Handles Duplicate Errors
# Run on: security-core VM 220 (root)
# Script 4 of chapter 9 in this part

sudo -u wazuh-collector python3 - <<'PY'
import psycopg
import uuid
from datetime import datetime, timezone

event_id = "WAZUH-DUPLICATE-ROLLBACK-" + uuid.uuid4().hex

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
            values = (
                event_id,
                datetime.now(timezone.utc),
                100106,
                12
            )

            # 1st: normal INSERT
            with conn.transaction():
                conn.execute("""
                    INSERT INTO incident.alert_events (
                        event_id,
                        event_timestamp,
                        rule_id,
                        rule_level
                    )
                    VALUES (%s, %s, %s, %s)
                """, values)

            print("FIRST INSERT: PASS")

            # 2nd: INSERT the same ID to cause a duplicate
            try:
                with conn.transaction():
                    conn.execute("""
                        INSERT INTO incident.alert_events (
                            event_id,
                            event_timestamp,
                            rule_id,
                            rule_level
                        )
                        VALUES (%s, %s, %s, %s)
                    """, values)

            except psycopg.errors.UniqueViolation as error:
                if error.sqlstate != "23505":
                    raise
                print("DUPLICATE DETECTED: PASS")

            # Check that the transaction is still usable after the duplicate error
            conn.execute("SELECT 1")
            print("CONNECTION RECOVERY: PASS")

            raise RuntimeError("INTENTIONAL_ROLLBACK")

except RuntimeError as error:
    if str(error) != "INTENTIONAL_ROLLBACK":
        raise
    print("ROLLBACK: completed")
    print("TEST DATA: NOT COMMITTED")
PY
