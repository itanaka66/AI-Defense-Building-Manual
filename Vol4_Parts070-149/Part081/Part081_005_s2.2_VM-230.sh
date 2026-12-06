cd /opt/ai-defense-manager || exit 1

echo "===== 1. APPLY CLI HELP UPDATE ====="
python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/api_tokens.py")
s = p.read_text()
old = 'help="Comma-separated scopes: read,analyze,approve"'
new = 'help="Comma-separated scopes: read,analyze,approve,recovery"'

count = s.count(old)
if count != 1:
    print(f"SOURCE_MISMATCH: expected exactly 1 occurrence, found {count}")
    raise SystemExit(1)

p.write_text(s.replace(old, new, 1))
print("CLI_HELP_UPDATED")
PY
if [ $? -ne 0 ]; then
    echo "SOURCE_EDIT_FAILED"
    exit 1
fi

echo
echo "===== 2. COMPILE CHECK ====="
venv/bin/python -m py_compile app/cli/api_tokens.py app/api/recovery.py app/services/api_tokens.py app/main.py
COMPILE_RC=$?
echo "COMPILE_EXIT=$COMPILE_RC"

echo
echo "===== 3. RECOVERY API TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_recovery_api -v
RECOVERY_RC=$?
echo "RECOVERY_TEST_EXIT=$RECOVERY_RC"

echo
echo "===== 4. TOKEN TESTS ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest tests.test_api_tokens -v
TOKEN_RC=$?
echo "TOKEN_TEST_EXIT=$TOKEN_RC"

echo
echo "===== 5. FULL TEST SUITE ====="
PYTHONPATH="$PWD" venv/bin/python -m unittest discover -s tests -p 'test_*.py' -v
FULL_RC=$?
echo "FULL_TEST_EXIT=$FULL_RC"

echo
echo "===== 6. FINAL SOURCE CHECK ====="
grep -n 'Comma-separated scopes' app/cli/api_tokens.py
stat -c 'FILE=%n OWNER=%U GROUP=%G MODE=%a SIZE=%s' app/cli/api_tokens.py

echo
echo "===== RESULT SUMMARY ====="
echo "COMPILE=$COMPILE_RC RECOVERY=$RECOVERY_RC TOKEN=$TOKEN_RC FULL=$FULL_RC"
