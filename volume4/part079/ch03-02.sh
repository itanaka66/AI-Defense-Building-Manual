# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 79 — Chapter 3: Adding Execution States
# Section: 3.2 The DB Constraint
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXECUTION SCHEMA ====="
sed -n '1,115p' app/services/execution_gateway.py

echo
echo "===== 2. DATABASE INITIALIZATION ====="
grep -nE '^def initialize_database|^def |CREATE TABLE|ALTER TABLE|PRAGMA|EXECUTION_SCHEMA|executescript' \
  app/services/analysis_history.py

echo
echo "===== 3. DATABASE MIGRATION IMPLEMENTATION ====="
sed -n '1,150p' app/services/analysis_history.py

echo
echo "===== 4. EXECUTION GATEWAY TRANSACTION HANDLING ====="
sed -n '120,380p' app/services/execution_gateway.py

echo
echo "===== 5. EXECUTION SCHEMA TESTS ====="
sed -n '270,430p' tests/test_execution_gateway.py

echo
echo "===== 6. DATABASE BACKUP DIRECTORY METADATA ====="
stat -c '%A %U:%G %n' /root/ai-defense-manager-backups 2>/dev/null || true
