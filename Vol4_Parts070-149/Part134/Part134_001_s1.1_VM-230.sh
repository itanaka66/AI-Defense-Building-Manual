# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the foreign key setting on DB connection
# Changes: none

grep -n -A35 -B8 'def _connection' /var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py
