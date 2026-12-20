# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.3 Input/Output Types and Validation
# Run on: VM 230
# Script 6 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app/schemas")
targets = [
    "analysis.py",
    "security_event.py",
    "analysis_proposal.py",
    "action.py",
    "wazuh.py",
]

print("===== VM230: SCHEMA TYPES AND VALIDATION CONTRACTS =====")

for filename in targets:
    path = root / filename
    print(f"\n--- {filename} ---")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, ast.ClassDef):
            print(f"\nCLASS {node.name}")

            for child in node.body:
                if isinstance(child, ast.AnnAssign):
                    name = child.target.id if isinstance(child.target, ast.Name) else "?"
                    annotation = ast.unparse(child.annotation)
                    default = "required" if child.value is None else "has_default"
                    print(f"  FIELD {name}: {annotation} [{default}]")

                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    args = [arg.arg for arg in child.args.args]
                    print(f"  METHOD {child.name}({', '.join(args)})")

                elif isinstance(child, ast.Assign):
                    names = [
                        target.id for target in child.targets
                        if isinstance(target, ast.Name)
                    ]
                    if names:
                        print(f"  CLASS_CONSTANT {', '.join(names)}")

print("\nSCHEMA_CONTENT_SECRETS=NOT_REQUESTED")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
