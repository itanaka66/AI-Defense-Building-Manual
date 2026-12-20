# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 1: Adding principal_id to api_tokens
# Section: 1.1 The Migration
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/api_tokens.py only
# Purpose: add a backward-compatible migration for principal_id
# Changes: 1 shadow source file. No DB changes

set -e
cd /var/tmp/ai-defense-manager-shadow

# Create a backup before changes
cp -a app/services/api_tokens.py \
  app/services/api_tokens.py.pre-principal-id

# Insert an additional migration for a nullable principal_id into initialization
/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

needle = '''        conn.execute("""
            CREATE INDEX IF NOT EXISTS idx_api_tokens_expires_at
            ON api_tokens(expires_at)
        """)
'''

replacement = needle + '''        columns = {
            row["name"]
            for row in conn.execute("PRAGMA table_info(api_tokens)").fetchall()
        }
        if "principal_id" not in columns:
            conn.execute(
                "ALTER TABLE api_tokens ADD COLUMN principal_id TEXT"
            )
'''

if source.count(needle) != 1:
    raise SystemExit("EXPECTED_INITIALIZATION_BLOCK_NOT_UNIQUE")

path.write_text(source.replace(needle, replacement, 1))
print("SHADOW_SOURCE_UPDATED")
PY

# Check the syntax only. The DB initialization function is not run
/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/api_tokens.py

echo "SYNTAX_CHECK=PASS"
