# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 119 — Chapter 4: Always Closing SQLite Connections
# Section: 4.1 Fixing Connection Management
# Run on: VM 230
# Script 2 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax and diff audit of the connection management change
# Changes: none (read and syntax check only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile app/services/api_tokens.py

git diff -- app/services/api_tokens.py 2>/dev/null || diff -u \
  /opt/ai-defense-manager/app/services/api_tokens.py \
  app/services/api_tokens.py

grep -n -E 'with _connect|with _connection|def _connection|conn\.close' \
  app/services/api_tokens.py
