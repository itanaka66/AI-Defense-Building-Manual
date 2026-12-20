# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 76 — Chapter 4: Issuing a Token Just for Approval
# Section: 4.1 Checking How Issuance Works
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. TOKEN ISSUE VALIDATION ====="
sed -n '1,108p' app/services/api_tokens.py

echo
echo "===== 2. TOKEN LIST OUTPUT FIELDS ====="
sed -n '109,146p' app/services/api_tokens.py

echo
echo "===== 3. CLI SCOPE HELP TEXT ====="
grep -n -A5 -B3 '"--scopes"' app/cli/api_tokens.py

echo
echo "TOKEN_ISSUE_VALIDATION_INSPECTION_COMPLETE"
