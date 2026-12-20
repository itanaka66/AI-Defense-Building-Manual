# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 4: Testing the Masking Step
# Section: 4.2 Model and Settings
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== VM230: SANITIZER AND MODEL CONFIGURATION STATIC AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- Configuration source (secret values masked) ---"
sed -E \
  -e 's/(password|token|secret|api[_-]?key)([[:space:]]*:[[:space:]]*).*/\1\2<REDACTED>/I' \
  -e 's/(password|token|secret|api[_-]?key)([[:space:]]*=[[:space:]]*).*/\1\2<REDACTED>/I' \
  app/core/config.py

echo
echo "--- Model and Ollama configuration references ---"
grep -RInE 'MODEL_NAME|ollama_base_url|analysis_timeout_seconds|OLLAMA_MODEL|qwen3:8b' \
  app /etc/systemd/system/ai-defense-manager.service \
  --include='*.py' --include='*.service' 2>/dev/null |
  sed -E 's/(token|password|secret|api[_-]?key)([^,; ]*)/REDACTED/Ig'

echo
echo "--- Existing sanitizer tests ---"
find . -maxdepth 4 -type f \
  \( -iname '*sanitiz*test*.py' -o -iname 'test*sanitiz*.py' \) \
  -print

echo
echo "--- Test framework configuration ---"
grep -nE 'pytest|testpaths|python_files|ruff|mypy' \
  pyproject.toml pytest.ini setup.cfg tox.ini 2>/dev/null || true

echo
echo "SOURCE_MODIFIED=NO"
echo "TESTS_EXECUTED=NO"
echo "DATABASE_READ=NO"
echo "OLLAMA_REQUESTED=NO"
