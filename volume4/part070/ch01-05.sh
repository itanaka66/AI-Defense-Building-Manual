# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.3 Input/Output Types and Validation
# Run on: VM 230
# Script 5 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "api/analysis.py",
    "api/wazuh.py",
    "services/ai_analysis.py",
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "services/analysis_history.py",
    "schemas/analysis.py",
    "schemas/security_event.py",
    "schemas/analysis_proposal.py",
]

print("===== VM230: EXISTING AI INTERFACE CONTRACTS =====")

for relative in targets:
    path = root / relative
    print(f"\n--- {relative} ---")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"AST_READ_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [arg.arg for arg in node.args.args]
            print(f"FUNCTION {node.name}({', '.join(args)})")

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS {node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(f"  FIELD {child.target.id}")
                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    print(f"  METHOD {child.name}")

print("\n--- Agent and policy files ---")
for directory in ("agents", "policies"):
    path = root / directory
    print(f"[{directory}]")
    if path.exists():
        for item in sorted(path.rglob("*")):
            if item.is_file() and "__pycache__" not in item.parts:
                print(item.relative_to(root))

print("\nREAD_ONLY_AST_INSPECTION=YES")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
