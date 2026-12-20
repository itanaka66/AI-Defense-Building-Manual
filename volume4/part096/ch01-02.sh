# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 96 — Chapter 1: Investigating What Needs Separating
# Section: 1.1 Listening and the DB Location
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== DATABASE PATH CONFIGURATION ====="
grep -RInE 'DATABASE|DB_PATH|SQLITE|database_path|ai-defense\.db' \
  app config \
  --include='*.py' --include='*.yaml' --include='*.yml' \
  --include='*.toml' 2>/dev/null | head -80

echo
echo "===== APPLICATION LIFESPAN ====="
sed -n '1,180p' app/main.py

echo
echo "===== DATABASE INITIALIZATION ====="
grep -nE 'def initialize_database|def get_connection|DB_PATH|DATABASE_PATH|sqlite3.connect|def _' \
  app/services/analysis_history.py | head -100

echo
echo "===== SERVICE ENVIRONMENT FILE REFERENCES ====="
systemctl show ai-defense-manager.service -p EnvironmentFiles
