# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB path in the staging file
# Changes: none (read-only)

grep -n '^DB_PATH' /var/tmp/analysis_history.production.py
