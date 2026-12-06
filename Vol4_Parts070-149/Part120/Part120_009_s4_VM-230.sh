# Run on: ai-defense-manager VM
# Run as: root
# Purpose: make the fixed UID values in the CLI tests fit the environment
# Changes: shadow test file only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("tests/test_api_tokens_cli.py")
source = path.read_text()

if "import os\n" not in source:
    source = source.replace("import io\n", "import io\nimport os\n", 1)

old = 'actor="uid:0"'
new = 'actor=f"uid:{os.geteuid()}"'

count = source.count(old)
if count != 2:
    raise SystemExit(f"EXPECTED_TWO_REPLACEMENTS: found={count}")

source = source.replace(old, new)
path.write_text(source)

print("UID_EXPECTATIONS_UPDATED:", count)
PY
