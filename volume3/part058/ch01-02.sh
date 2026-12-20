# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 1: Reading the CLI and Token Handling
# Section: 1.2 Token Handling
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN SERVICE SECURITY REVIEW ====="

echo
echo "--- 1. Token service source ---"
nl -ba app/services/api_tokens.py | sed -n '1,260p'

echo
echo "--- 2. Database path configuration ---"
grep -R -n \
  "DB_PATH\|DATABASE_PATH\|ai-defense.db" \
  app/core app/services --include='*.py'

echo
echo "--- 3. CLI and wrapper ownership ---"
stat -c '%A %a %U:%G %n' \
  app/cli \
  app/cli/api_tokens.py \
  app/services/api_tokens.py \
  /usr/local/sbin/aidm-api-token

echo
echo "--- 4. Root home directory permissions ---"
namei -l /root/.local/share/ai-defense-manager/tokens

echo
echo "SOURCE_FILES_MODIFIED=NO"
echo "TOKEN_VALUES_DISPLAYED=NO"
echo "TOKEN_ISSUED=NO"
echo "TOKEN_REVOKED=NO"
echo "DATABASE_CHANGED=NO"
