# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.4 The Flow of Model Queries
# Run on: VM 230
# Script 8 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

base = Path("/opt/ai-defense-manager/app")

targets = [
    "services/ai_analysis.py",
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "core/config.py",
    "api/analysis.py",
    "api/wazuh.py",
]

print("===== VM230: AI ENGINE DEPENDENCY MAP =====")

for relative in targets:
    path = base / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.Import):
            names = [alias.name for alias in node.names]
            print("IMPORT:", ", ".join(names))

        elif isinstance(node, ast.ImportFrom):
            names = [alias.name for alias in node.names]
            print(f"FROM {node.module}: {', '.join(names)}")

        elif isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            calls = set()
            for child in ast.walk(node):
                if isinstance(child, ast.Call):
                    func = child.func
                    if isinstance(func, ast.Name):
                        calls.add(func.id)
                    elif isinstance(func, ast.Attribute):
                        calls.add(func.attr)

            print(f"FUNCTION {node.name}")
            if calls:
                print("  CALLS:", ", ".join(sorted(calls)))

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS {node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(f"  CONFIG_FIELD: {child.target.id}")
                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    print(f"  METHOD: {child.name}")

print("\nDEPENDENCY_NAMES_ONLY=YES")
print("CONFIG_VALUES_DISPLAYED=NO")
print("SECRETS_READ=NO")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
