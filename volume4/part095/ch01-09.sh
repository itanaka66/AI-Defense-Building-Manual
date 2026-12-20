# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.3 DB Processing at Startup
# Run on: VM 230
# Script 9 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== EXECUTION SCHEMA MIGRATION ====="
sed -n '1,180p' app/services/execution_gateway.py

echo
echo "===== MIGRATION TESTS ====="
grep -R -n -E 'migrate_execution_schema|execution_records_new|legacy|migration' \
  tests | head -100
