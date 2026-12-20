# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 7 — Chapter 7: DB Failures and the Read Position
# Section: 7.2 Separating DB Errors
# Run on: security-core VM 220 (root)
# Script 1 of chapter 7 in this part

cat > /tmp/test_step330_26b.py <<'PY'
import copy
import importlib.util
from unittest.mock import MagicMock

spec = importlib.util.spec_from_file_location(
    "collector_step330_26b",
    "/usr/local/lib/wazuh-collector/collector.py",
)
c = importlib.util.module_from_spec(spec)
spec.loader.exec_module(c)

alert = {
    "id": "step330-26b-test",
    "timestamp": "2026-11-19T07:00:00+09:00",
    "rule": {
        "id": 100001,
        "level": 10,
        "description": "test",
        "groups": [],
        "mitre": {},
    },
    "agent": {"id": "001", "name": "agent"},
    "manager": {"name": "manager"},
    "decoder": {"name": "decoder"},
    "data": {},
}

import json
line = (json.dumps(alert) + "\n").encode()

# 1. DB failure must propagate to run() caller.
connection = MagicMock()
connection.transaction.side_effect = RuntimeError("simulated DB failure")

try:
    c.process_line(connection, line)
except RuntimeError as error:
    assert str(error) == "simulated DB failure"
else:
    raise AssertionError("DB failure was swallowed")

print("PASS: DB failure propagates")

# 2. Duplicate event is handled without propagating.
connection = MagicMock()
duplicate = c.psycopg.errors.UniqueViolation("duplicate")
duplicate.sqlstate = "23505"
connection.transaction.side_effect = duplicate

c.process_line(connection, line)
print("PASS: duplicate event handled")

# 3. Non-duplicate database errors must propagate.
connection = MagicMock()
other_error = c.psycopg.errors.InsufficientPrivilege("permission denied")
connection.transaction.side_effect = other_error

try:
    c.process_line(connection, line)
except c.psycopg.errors.InsufficientPrivilege:
    pass
else:
    raise AssertionError("Non-duplicate DB error was swallowed")

print("PASS: non-duplicate DB error propagates")

# 4. Invalid JSON must not reach the database.
connection = MagicMock()
c.process_line(connection, b'{"broken":')
connection.execute.assert_not_called()
print("PASS: invalid JSON does not reach DB")

# 5. Invalid alert must not reach the database.
connection = MagicMock()
c.process_line(connection, b'{"id":"invalid"}\n')
connection.execute.assert_not_called()
print("PASS: invalid alert does not reach DB")

print("PASS: STEP330-26B ALL TESTS")
PY

python3 /tmp/test_step330_26b.py
