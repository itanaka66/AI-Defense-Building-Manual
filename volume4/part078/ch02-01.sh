# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 78 — Chapter 2: Integration Tests for the Approval API
# Section: 2.1 How the Tests Are Isolated
# Run on: VM 230
# Script 1 of chapter 2 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. DATABASE PATH CONFIGURATION ====="
grep -nE 'DB_PATH|def initialize_database|def _connection|CREATE TABLE.*(action_proposals|action_approvals|audit_logs)' \
  app/services/analysis_history.py app/services/api_tokens.py

echo
echo "===== 2. APPROVAL SERVICE TEST ISOLATION ====="
grep -nE -C 3 \
  'TemporaryDirectory|:memory:|_connection|DB_PATH|initialize_database|decide_action|reason' \
  tests/test_action_approval.py

echo
echo "===== 3. TOKEN AUTH TEST ISOLATION ====="
grep -nE -C 3 \
  'TemporaryDirectory|:memory:|DB_PATH|verify_token|require_scope|patch' \
  tests/test_api_tokens.py tests/test_security_analysis_api.py

echo
echo "===== 4. AUTH DEPENDENCY IMPLEMENTATION ====="
sed -n '1,240p' app/core/api_auth.py

echo
echo "===== 5. DATABASE INITIALIZATION ENTRY POINTS ====="
grep -RInE --include='*.py' \
  'initialize_database\\(|initialize_api_token_store\\(|lifespan|DB_PATH[[:space:]]*=' \
  app tests

echo
echo "===== 6. SERVICE STATE (READ ONLY) ====="
systemctl show ai-defense-manager.service \
  -p MainPID -p ActiveState -p SubState -p NRestarts
