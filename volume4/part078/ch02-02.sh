# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 2: Integration Tests for the Approval API
# Section: 2.1 How the Tests Are Isolated
# Run on: VM 230
# Script 2 of chapter 2 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. TEMPORARY DATABASE SCHEMA SOURCE ====="
sed -n '35,145p' app/services/analysis_history.py

echo
echo "===== 2. TOKEN ISSUE API SOURCE ====="
grep -nE '^def (issue_token|verify_token|initialize_api_token_store)|^ALLOWED_SCOPES' \
  app/services/api_tokens.py
sed -n '35,155p' app/services/api_tokens.py

echo
echo "===== 3. APPROVAL SERVICE DATABASE OPERATIONS ====="
sed -n '1,240p' app/services/action_approval.py

echo
echo "===== 4. APPROVAL TEST HTTP CLIENT SETUP ====="
sed -n '160,225p' tests/test_action_approval.py

echo
echo "===== 5. DATABASE INITIALIZATION REFERENCES ====="
grep -RInE --include='*.py' \
  'initialize_database|initialize_api_token_store|DB_PATH' app tests

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
