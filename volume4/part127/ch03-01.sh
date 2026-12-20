# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 127 — Chapter 3: Analysis History Policy Tests
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: port the analysis history policy tests to the shadow
# Changes: only the shadow's tests/test_analysis_history_policy.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

test ! -e tests/test_analysis_history_policy.py || {
  echo "Target already exists; refusing to overwrite"
  exit 1
}

cp /opt/ai-defense-manager/tests/test_analysis_history_policy.py \
   tests/test_analysis_history_policy.py

sed -i '1i import sqlite3' tests/test_analysis_history_policy.py

sed -i '/self.connection.executescript(SCHEMA)/a\        self.connection.execute("ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT")' \
  tests/test_analysis_history_policy.py

echo "Copied and adjusted test file"
