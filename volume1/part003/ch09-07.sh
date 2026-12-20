# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 3 — Chapter 9: Checking and Fixing the DB Insert
# Section: 9.5 Fixing the Duplicate Handling
# Run on: security-core VM 220 (root)
# Script 7 of chapter 9 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/lib/wazuh-collector/collector.py")
source = path.read_text(encoding="utf-8")

old_sql = """    %(mitre)s
)
ON CONFLICT (event_id) DO NOTHING
"""

new_sql = """    %(mitre)s
)
"""

old_process = """    with connection.transaction():
        connection.execute(INSERT_SQL, event)
"""

new_process = """    try:
        with connection.transaction():
            connection.execute(INSERT_SQL, event)
    except psycopg.errors.UniqueViolation as error:
        if error.sqlstate != "23505":
            raise
        logging.info("Duplicate alert skipped")
"""

if source.count(old_sql) != 1:
    raise SystemExit("ERROR: SQL target mismatch; no changes made")

if source.count(old_process) != 1:
    raise SystemExit("ERROR: process_line target mismatch; no changes made")

updated = source.replace(old_sql, new_sql, 1)
updated = updated.replace(old_process, new_process, 1)

temporary = path.with_suffix(".py.new")
temporary.write_text(updated, encoding="utf-8")
temporary.chmod(path.stat().st_mode)

temporary.replace(path)

print("PATCH: applied")
PY
