# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 1: Keeping Issuance and Revocation in the Audit Log
# Section: 1.4 Reviewing It
# Run on: VM 230
# Script 4 of chapter 1 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN SERVICE / CLI DIFF ====="
git diff -- app/services/api_tokens.py app/cli/api_tokens.py tests/test_api_tokens.py

echo
echo "===== 2. TOKEN FUNCTION CALL SITES ====="
grep -R -nE 'issue_token\(|revoke_token\(' app tests \
  --include='*.py' \
  --exclude-dir='__pycache__'

echo
echo "===== 3. CLI ACTOR HANDOFF ====="
grep -nE 'import os|actor =|issue_token\(|revoke_token\(' app/cli/api_tokens.py

echo
echo "===== 4. AUDIT TABLE SCHEMA REFERENCES ====="
grep -R -nE 'CREATE TABLE.*audit_logs|audit_logs \(' app/services \
  --include='*.py' \
  --exclude-dir='__pycache__'
