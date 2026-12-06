# Run on: ai-defense-manager VM
# Run as: root
# Purpose: create a file for placement from the Analysis History test without the duplicate import
# Changes: temporary file in /var/tmp only

sed '2{/^import sqlite3$/d;}' /var/tmp/ai-defense-manager-shadow/tests/test_analysis_history_policy.py > /var/tmp/test_analysis_history_policy.production.py
