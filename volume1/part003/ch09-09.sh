# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.7 Insert Test with the Production Code
# Run on: security-core VM 220 (root)
# Script 9 of chapter 9 in this part

sudo -u wazuh-collector python3 - <<'PY'
import importlib.util
import json
import psycopg

path = "/usr/local/lib/wazuh-collector/collector.py"
spec = importlib.util.spec_from_file_location("collector", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

sample = {
    "id": "WAZUH-PROCESS-LINE-ROLLBACK-20261118-001",
    "timestamp": "2026-11-18T10:30:00.000+0000",
    "agent": {"id": "004", "name": "postgresql"},
    "manager": {"name": "security-core"},
    "decoder": {"name": "postgresql"},
    "rule": {
        "id": "100106",
        "level": 12,
        "description": "Collector process_line test",
        "groups": ["postgresql", "authentication_failed"],
        "mitre": {"id": ["T1110"]}
    },
    "data": {
        "srcip": "192.0.2.10",
        "srcport": "54321",
        "pwd": "MUST_NOT_BE_STORED"
    },
    "full_log": "MUST_NOT_BE_STORED"
}

line = (json.dumps(sample) + "\n").encode("utf-8")

try:
    with psycopg.connect(**module.DB_CONFIG) as conn:
        with conn.transaction():
            module.process_line(conn, line)
            print("FIRST PROCESS: PASS")

            module.process_line(conn, line)
            print("DUPLICATE PROCESS: PASS")

            conn.execute("SELECT 1")
            print("CONNECTION RECOVERY: PASS")

            raise RuntimeError("INTENTIONAL_ROLLBACK")

except RuntimeError as error:
    if str(error) != "INTENTIONAL_ROLLBACK":
        raise
    print("ROLLBACK: completed")
    print("TEST DATA: NOT COMMITTED")
PY
