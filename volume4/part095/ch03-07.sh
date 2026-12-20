# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.4 Loading Settings and Routes
# Run on: VM 230
# Script 7 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== SYSTEMD RUNTIME CONFIG ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p WorkingDirectory -p ExecStart -p EnvironmentFiles

echo
echo "===== CONFIG STRUCTURE (NAMES ONLY) ====="
/opt/ai-defense-manager/venv/bin/python - <<'PY'
import ast
from pathlib import Path

path = Path("app/core/config.py")
tree = ast.parse(path.read_text())

for node in ast.walk(tree):
    if isinstance(node, ast.ClassDef):
        print("CLASS:", node.name)
        for item in node.body:
            if isinstance(item, ast.AnnAssign) and isinstance(item.target, ast.Name):
                print("  FIELD:", item.target.id)
            elif isinstance(item, ast.Assign):
                for target in item.targets:
                    if isinstance(target, ast.Name):
                        print("  SETTING:", target.id)

print("CONFIG_SYNTAX: OK")
PY

echo
echo "===== ENVIRONMENT FILE METADATA (NO CONTENT) ====="
systemctl show ai-defense-manager.service -p EnvironmentFiles --value
