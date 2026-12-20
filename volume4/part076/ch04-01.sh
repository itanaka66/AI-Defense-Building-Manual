# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 4: Issuing a Token Just for Approval
# Section: 4.1 Checking How Issuance Works
# Run on: VM 230
# Script 1 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN ISSUE FUNCTION REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -E 'issue_token|list_tokens|revoke_token|initialize_api_token_store' \
  app tests scripts 2>/dev/null || true

echo
echo "===== 2. TOKEN MANAGEMENT FILES ====="
find app scripts -maxdepth 3 -type f \
  \( -iname '*token*' -o -iname '*auth*' \) \
  -printf '%p | %u:%g | %m | %s bytes\n' 2>/dev/null

echo
echo "===== 3. TOKEN SERVICE PUBLIC FUNCTIONS ====="
grep -n '^def ' app/services/api_tokens.py

echo
echo "===== 4. SERVICE START CONFIGURATION (NO ENV VALUES) ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ExecStart -p WorkingDirectory \
  -p ActiveState -p SubState -p NRestarts

echo
echo "===== 5. TOKEN ISSUE DOCUMENTATION REFERENCES ====="
grep -R -n --exclude-dir=venv --exclude='*.pyc' \
  -i -E 'API token|token issuance|issue.*token|approve.*scope' \
  README* docs 2>/dev/null | head -80 || true

echo
echo "TOKEN_ISSUANCE_DISCOVERY_COMPLETE"
