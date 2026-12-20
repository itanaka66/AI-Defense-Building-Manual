# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.5 Testing That SQL Statements Are Not Output
# Run on: the Proxmox host (root@pve)
# Script 4 of chapter 3 in this part

pct exec 109 -- python3 - <<'PY'
import importlib.util

path = "/usr/local/sbin/postgresql-wazuh-filter.py"
spec = importlib.util.spec_from_file_location("pgfilter", path)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

tests = [
    (
        "2026-11-18 14:00:00 JST [1234] app@db ERROR: test error "
        "STATEMENT: UPDATE secret_table SET password='SECRET_SQL_VALUE'",
        "POSTGRESQL_ERROR"
    ),
    (
        "2026-11-18 14:01:00 JST [1235] app@db FATAL: password authentication failed for user SECRET_USER",
        "POSTGRESQL_AUTH_FAILURE"
    ),
    (
        "2026-11-18 14:02:00 JST [1236] app@db WARNING: test warning",
        "POSTGRESQL_WARNING"
    ),
]

for raw, expected in tests:
    result = module.classify(raw)
    assert result is not None and expected in result, "Classification failed"
    assert "SECRET_SQL_VALUE" not in result
    assert "SECRET_USER" not in result
    assert "UPDATE" not in result
    assert "password authentication failed" not in result

print("PASS: SQL text excluded")
print("PASS: User information excluded")
print("PASS: Raw error messages excluded")
print("PASS: Only fixed event names are emitted")
PY
