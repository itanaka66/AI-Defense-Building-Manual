# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 2: Fixing How the Token File Is Written
# Section: 2.4 Checking the Copy and Imports
# Run on: VM 230
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN CLI BACKUP AND IMPORT VERIFICATION ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"

echo
echo "--- 1. Recorded original hash ---"
cat "$BACKUP_DIR/SHA256.before"

echo
echo "--- 2. Actual backup hash ---"
sha256sum "$BACKUP_DIR/api_tokens.py.before"

echo
echo "--- 3. Compare recorded hash with backup ---"
EXPECTED="$(awk '{print $1}' "$BACKUP_DIR/SHA256.before")"
ACTUAL="$(sha256sum "$BACKUP_DIR/api_tokens.py.before" | awk '{print $1}')"
if [ "$EXPECTED" = "$ACTUAL" ]; then
    echo "BACKUP_INTEGRITY=PASS"
else
    echo "BACKUP_INTEGRITY=FAIL"
fi

echo
echo "--- 4. Current imports ---"
sed -n '1,35p' app/cli/api_tokens.py

echo
echo "--- 5. Writer implementation ---"
sed -n '/^def _write_token_file/,/^def main/p' app/cli/api_tokens.py

echo
echo "--- 6. Required module availability ---"
./venv/bin/python - <<'PY'
import app.cli.api_tokens as module
print("OS_IMPORT=" + ("PASS" if hasattr(module, "os") else "FAIL"))
print("STAT_IMPORT=" + ("PASS" if hasattr(module, "stat") else "FAIL"))
print("PATH_IMPORT=" + ("PASS" if hasattr(module, "Path") else "FAIL"))
PY

echo
echo "PRODUCTION_DATABASE_ACCESSED=NO"
echo "TOKEN_ISSUED=NO"
echo "SERVICE_RESTARTED=NO"
