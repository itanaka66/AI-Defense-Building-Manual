# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the syntax and imports of the temporary file
# Changes: only the temporary cache created by py_compile

grep -n '^import sqlite3$' /var/tmp/test_analysis_history_policy.production.py && /var/tmp/aidm-test-venv/bin/python -m py_compile /var/tmp/test_analysis_history_policy.production.py
