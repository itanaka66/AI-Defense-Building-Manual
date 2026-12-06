# Run on: ai-defense-manager VM
# Run as: root
# Purpose: set the Row format on the integration test's SQLite connection
# Changes: only the shadow's tests/test_execution_gateway.py

cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_execution_gateway.py")
source = path.read_text()

old = '''            conn = sqlite3.connect(db_path)
            try:
                conn.execute("PRAGMA foreign_keys = ON")
                conn.execute("""
                    CREATE TABLE action_proposals (
'''

new = '''            conn = sqlite3.connect(db_path)
            conn.row_factory = sqlite3.Row
            try:
                conn.execute("PRAGMA foreign_keys = ON")
                conn.execute("""
                    CREATE TABLE action_proposals (
'''

count = source.count(old)
if count != 1:
    raise SystemExit(
        f"安全停止: 対象箇所が1件ではありません (count={count})。変更していません。"
    )

path.write_text(source.replace(old, new, 1))
print("test_connection_row_factory: added")
print("replacement_count:", count)
PY
