# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 5: Recovering the 1,898 Events
# Run on: VM 220
# Script 1 of chapter 5 in this part

python3 - <<'PY'
import gzip
import json
import importlib.util
from pathlib import Path
import psycopg

spec = importlib.util.spec_from_file_location(
    "wazuh_collector",
    "/usr/local/lib/wazuh-collector/collector.py"
)
collector = importlib.util.module_from_spec(spec)
spec.loader.exec_module(collector)

files = [
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-17.json.gz"),
    Path("/var/ossec/logs/alerts/2026/Nov/ossec-alerts-18.json.gz"),
]

expected = {
    "records": 2664,
    "inserted": 1898,
    "duplicates": 766,
    "rejected": 0,
}

connection = psycopg.connect(**collector.DB_CONFIG)
counts = {
    "records": 0,
    "inserted": 0,
    "duplicates": 0,
    "rejected": 0,
}
seen_ids = set()

try:
    if connection.info.user != "wazuh_collector":
        raise RuntimeError("Unexpected database role; refusing recovery")

    with connection.transaction():
        for path in files:
            if not path.is_file():
                raise FileNotFoundError(path)

            with gzip.open(path, "rt", encoding="utf-8") as source:
                for line in source:
                    counts["records"] += 1
                    alert = json.loads(line)
                    event = collector.extract_event(alert)

                    if event is None:
                        counts["rejected"] += 1
                        continue

                    event_id = event["event_id"]
                    if event_id in seen_ids:
                        raise RuntimeError("Duplicate archive event ID")
                    seen_ids.add(event_id)

                    try:
                        with connection.transaction():
                            connection.execute(
                                collector.INSERT_SQL,
                                event
                            )
                        counts["inserted"] += 1
                    except psycopg.errors.UniqueViolation as error:
                        if error.sqlstate != "23505":
                            raise
                        counts["duplicates"] += 1

        if counts != expected:
            raise RuntimeError(
                f"Count mismatch; transaction will roll back: {counts}"
            )

    print("RECOVERY_STATUS: COMMITTED")
    print("DB_ROLE:", connection.info.user)
    for key, value in counts.items():
        print(f"{key.upper()}:", value)

except Exception as error:
    print("RECOVERY_STATUS: FAILED; TRANSACTION ROLLED BACK")
    print("ERROR_TYPE:", type(error).__name__)
    print("COUNTS_AT_FAILURE:", counts)

finally:
    connection.close()
PY
