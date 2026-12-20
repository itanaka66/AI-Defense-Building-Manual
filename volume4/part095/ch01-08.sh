# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.3 DB Processing at Startup
# Run on: VM 230
# Script 8 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== DATABASE INITIALIZATION ====="
grep -R -n -E 'def initialize_database|def initialize_api_token_store|CREATE TABLE|DROP TABLE|ALTER TABLE|INSERT OR IGNORE|CREATE INDEX' \
  app | head -160

echo
echo "===== INITIALIZATION IMPLEMENTATIONS ====="
grep -R -l -E 'def initialize_database|def initialize_api_token_store' app \
  | while read -r file; do
      echo
      echo "--- $file ---"
      grep -n -A100 -B10 -E 'def initialize_database|def initialize_api_token_store' "$file"
    done
