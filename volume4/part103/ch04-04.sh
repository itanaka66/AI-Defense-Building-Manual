# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 103 — Chapter 4: Making Authentication Common
# Section: 4.3 The Whole Test Suite and Syntax
# Run on: VM 230
# Script 4 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: the whole shadow environment
# Purpose: final check of all tests and Python syntax
# Read-only: no changes other than the temporary test DB
# Production source, production DB and production services are not touched at all

set -e
cd /var/tmp/ai-defense-manager-shadow

echo "===== FULL SHADOW TEST SUITE ====="
runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python \
  -m unittest discover -s tests -p 'test_*.py' -v

echo
echo "===== ALL PYTHON SOURCE SYNTAX ====="
runuser -u ai-defense -- env PYTHONDONTWRITEBYTECODE=1 \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
import ast
from pathlib import Path

files = sorted(Path(".").rglob("*.py"))
for path in files:
    if any(part in {".venv", "__pycache__"} for part in path.parts):
        continue
    ast.parse(path.read_text(encoding="utf-8"), filename=str(path))

print(f"PYTHON_FILES_CHECKED: {len(files)}")
print("ALL_PYTHON_SYNTAX_OK")
PY
