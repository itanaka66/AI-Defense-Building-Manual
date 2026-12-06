# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the production/shadow diff of the authentication files
# Changes: none (read-only)

PROD=/opt/ai-defense-manager
SHADOW=/var/tmp/ai-defense-manager-shadow

echo "=== PRODUCTION SHA256 ==="
sha256sum \
  "$PROD/app/core/api_auth.py" \
  "$PROD/tests/test_api_auth.py"

echo "=== SHADOW SHA256 ==="
sha256sum \
  "$SHADOW/app/core/api_auth.py" \
  "$SHADOW/tests/test_api_auth.py"

echo "=== API AUTH DIFF ==="
diff -u \
  "$PROD/app/core/api_auth.py" \
  "$SHADOW/app/core/api_auth.py"

echo "=== AUTH TEST DIFF ==="
diff -u \
  "$PROD/tests/test_api_auth.py" \
  "$SHADOW/tests/test_api_auth.py"
