# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 1: Isolating Why There Are 0 Events
# Section: 1.1 How the Indexer Search Works
# Run on: VM 220
# Script 2 of chapter 1 in this part

set -euo pipefail
cd /opt/ai-defense-relay

echo "===== 1. CREDENTIAL FILE NAMES (NOT CONTENTS) ====="
python3 - <<'PY'
import ast
from pathlib import Path

tree = ast.parse(Path("relay.py").read_text())
for node in ast.walk(tree):
    if isinstance(node, ast.Call) and isinstance(node.func, ast.Name):
        if node.func.id == "credential" and node.args:
            arg = node.args[0]
            if isinstance(arg, ast.Constant) and isinstance(arg.value, str):
                print(f"CREDENTIAL_NAME={arg.value}")
            else:
                print("CREDENTIAL_NAME=<dynamic>")
PY

echo
echo "===== 2. INDEXER QUERY BUILDER ====="
sed -n '195,245p' relay.py

echo
echo "===== 3. INDEXER CREDENTIAL DIRECTORY METADATA ====="
PID="$(systemctl show ai-defense-relay.service -p MainPID --value)"
CRED_DIR="$(tr '\0' '\n' < "/proc/$PID/environ" | sed -n 's/^CREDENTIALS_DIRECTORY=//p')"
if [ -n "$CRED_DIR" ] && [ -d "$CRED_DIR" ]; then
  find "$CRED_DIR" -maxdepth 1 -type f -printf 'CREDENTIAL_FILE=%f MODE=%m SIZE=%s\n' | sort
else
  echo "CREDENTIAL_DIRECTORY_UNAVAILABLE"
fi

echo
echo "===== READ-ONLY INSPECTION COMPLETE ====="
