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
