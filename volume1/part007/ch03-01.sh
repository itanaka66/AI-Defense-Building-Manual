# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 3: Testing Duplicate Handling on the Real DB
# Section: 3.2 The Test
# Run on: security-core VM 220 (root)
# Script 1 of chapter 3 in this part

cat > /tmp/test_step330_20e.py <<'PY'
import importlib.util
import json
import uuid
from datetime import datetime, timezone

import psycopg


SOURCE = "/usr/local/lib/wazuh-collector/collector.py"

spec = importlib.util.spec_from_file_location(
    "collector_step330_20e",
    SOURCE,
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)


class RollbackOnly(Exception):
    pass


def make_alert(event_id):
    return {
        "id": event_id,
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "rule": {
            "id": 100001,
            "level": 3,
            "description": "STEP330-20E rollback-only test",
            "groups": ["step330-test"],
            "mitre": {},
        },
        "agent": {
            "id": "000",
            "name": "security-core",
        },
        "manager": {
            "name": "security-core",
        },
        "decoder": {
            "name": "json",
        },
    }


prefix = "step33020e-" + uuid.uuid4().hex

first_alert = make_alert(prefix + "-duplicate")
next_alert = make_alert(prefix + "-next")

first_event = collector.extract_event(first_alert)

if first_event is None:
    raise RuntimeError("Test fixture validation failed")

connection = psycopg.connect(**collector.DB_CONFIG)

try:
    try:
        with connection.transaction():
            # Seed one event inside the outer transaction.
            connection.execute(
                collector.INSERT_SQL,
                first_event,
            )

            print("PASS: initial test event inserted")

            # Same event_id must trigger UniqueViolation.
            collector.process_line(
                connection,
                json.dumps(first_alert).encode("utf-8"),
            )

            print("PASS: duplicate event handled")

            if (
                connection.info.transaction_status
                != psycopg.pq.TransactionStatus.INTRANS
            ):
                raise AssertionError(
                    "Transaction did not recover after duplicate"
                )

            print("PASS: transaction remains usable after duplicate")

            # A different event must succeed on the same connection.
            collector.process_line(
                connection,
                json.dumps(next_alert).encode("utf-8"),
            )

            print("PASS: next event processed on same connection")

            if (
                connection.info.transaction_status
                != psycopg.pq.TransactionStatus.INTRANS
            ):
                raise AssertionError(
                    "Transaction unexpectedly left active state"
                )

            # Force rollback of every test INSERT.
            raise RollbackOnly()

    except RollbackOnly:
        pass

    if (
        connection.info.transaction_status
        != psycopg.pq.TransactionStatus.IDLE
    ):
        raise AssertionError("Connection did not return to IDLE")

    print("PASS: outer transaction rolled back")
    print("PASS: connection returned to IDLE")
    print("PASS: no test rows committed")

finally:
    connection.close()

print("PASS: STEP330-20E")
PY

python3 /tmp/test_step330_20e.py
