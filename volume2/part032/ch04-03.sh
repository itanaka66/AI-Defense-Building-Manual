# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 32 — Chapter 4: Preparing the Recovery
# Section: 4.3 A Trial That Is Rolled Back (Dry Run)
# Run on: VM 220
# Script 3 of chapter 4 in this part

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

class DryRunComplete(Exception):
    pass

connection = psycopg.connect(**collector.DB_CONFIG)
inserted = 0
duplicates = 0
rejected = 0
records = 0

try:
    try:
        with connection.transaction():
            for path in files:
                with gzip.open(path, "rt", encoding="utf-8") as source:
                    for line in source:
                        records += 1
                        try:
                            alert = json.loads(line)
                        except (json.JSONDecodeError, UnicodeDecodeError):
                            rejected += 1
                            continue

                        event = collector.extract_event(alert)
                        if event is None:
                            rejected += 1
                            continue

                        try:
                            with connection.transaction():
                                connection.execute(
                                    collector.INSERT_SQL,
                                    event
                                )
                            inserted += 1
                        except psycopg.errors.UniqueViolation as error:
                            if error.sqlstate != "23505":
                                raise
                            duplicates += 1

            raise DryRunComplete()
    except DryRunComplete:
        pass

    print("DB_ROLE:", connection.info.user)
    print("ARCHIVE_RECORDS:", records)
    print("WOULD_INSERT:", inserted)
    print("ALREADY_EXISTS:", duplicates)
    print("REJECTED:", rejected)
    print("TRANSACTION: ROLLED BACK")
finally:
    connection.close()
PY
