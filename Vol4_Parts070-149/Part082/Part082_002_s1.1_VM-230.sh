cd /opt/ai-defense-manager || exit 1

echo "===== 1. AUDIT LOG SCHEMA AND INITIALIZATION ====="
grep -R -n -A35 -B10 -E \
  'CREATE TABLE.*audit_logs|def .*audit|audit_logs' \
  app/services app --include='*.py' | head -300

echo
echo "===== 2. AUDIT LOG WRITERS ====="
grep -R -n -E \
  'INSERT INTO audit_logs|audit_logs.*INSERT|write_audit|save_audit|append_audit' \
  app --include='*.py'

echo
echo "===== 3. TOKEN TESTS ====="
sed -n '1,240p' tests/test_api_tokens.py

echo
echo "===== 4. TOKEN-RELATED AUDIT TESTS ====="
grep -R -n -i -E \
  'token.*audit|audit.*token|issue_token|revoke_token' \
  tests --include='test_*.py'
