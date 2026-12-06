TOKEN_FILE=/root/.local/share/ai-defense-manager/tokens/approval-token-20261127.txt

echo "===== APPROVAL TOKEN FILE METADATA ====="
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s bytes TYPE=%F' "$TOKEN_FILE"

echo
echo "===== PERMISSION CHECK ====="
if [ "$(stat -c '%U:%G:%a' "$TOKEN_FILE")" = "root:root:600" ] && [ -s "$TOKEN_FILE" ]; then
    echo "TOKEN_FILE_CHECK=PASS"
else
    echo "TOKEN_FILE_CHECK=FAIL"
fi
