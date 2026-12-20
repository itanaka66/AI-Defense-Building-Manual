# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 1: Reading the CLI and Token Handling
# Section: 1.1 The CLI
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN CLI SECURITY REVIEW ====="

echo
echo "--- 1. CLI implementation ---"
nl -ba app/cli/api_tokens.py | sed -n '1,300p'

echo
echo "--- 2. CLI entry point ---"
nl -ba app/cli/__init__.py | sed -n '1,160p'

echo
echo "--- 3. Executable wrapper ---"
stat -c '%A %a %U:%G %n' /usr/local/sbin/aidm-api-token
sed -n '1,160p' /usr/local/sbin/aidm-api-token

echo
echo "--- 4. Token-related directory permissions ---"
for p in \
  /root/.local \
  /root/.local/share \
  /root/.local/share/ai-defense-manager \
  /root/.local/share/ai-defense-manager/tokens
do
  if [ -e "$p" ]; then
    stat -c '%A %a %U:%G %n' "$p"
  else
    echo "NOT_PRESENT $p"
  fi
done

echo
echo "--- 5. Token service public functions ---"
grep -n '^def ' app/services/api_tokens.py

echo
echo "TOKEN_VALUES_DISPLAYED=NO"
echo "TOKEN_ISSUED=NO"
echo "TOKEN_REVOKED=NO"
echo "FILES_MODIFIED=NO"
echo "DATABASE_ACCESSED=NO"
