# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 3: Recovery Plan and Preparation
# Section: 3.3 Checking the DB Connection as the Collector's User
# Run on: security-core VM 220 (root)
# Script 2 of chapter 3 in this part

runuser -u wazuh-collector -- python3 - <<'PY'
import sys
sys.path.insert(0, "/usr/local/lib/wazuh-collector")

import collector

try:
    with collector.psycopg.connect(**collector.DB_CONFIG) as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT 1")
            print("database_connection=OK")
            print("basic_query=OK")
except Exception as exc:
    print("database_connection=FAILED")
    print("error_type=" + type(exc).__name__)
PY
