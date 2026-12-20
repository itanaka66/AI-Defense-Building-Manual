# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 82 — Chapter 3: CLI Tests
# Section: 3.1 How the Current Tests Are Built
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== 1. EXISTING TOKEN TESTS ====="
sed -n '1,280p' tests/test_api_tokens.py

echo
echo "===== 2. TEST CONFIGURATION ====="
find . -maxdepth 2 -type f \
  \( -name 'conftest.py' -o -name 'pytest.ini' -o -name 'pyproject.toml' -o -name 'setup.cfg' \) \
  -print

echo
echo "===== 3. CLI MODULE IMPORT CHECK ====="
venv/bin/python - <<'PY'
import app.cli.api_tokens as cli
print("CLI_IMPORT=OK")
print("DEFAULT_TOKEN_DIR_CONFIGURED=", cli.DEFAULT_TOKEN_DIR.is_absolute())
print("HAS_WRITE_TOKEN_FILE=", callable(cli._write_token_file))
print("HAS_REQUIRE_ROOT=", callable(cli._require_root))
PY
