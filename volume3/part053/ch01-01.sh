# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 1: The Processing Flow
# Section: 1.1 Functions and Call Relationships
# Run on: VM 230
# Script 1 of chapter 1 in this part

echo "===== VM230: EVENT PIPELINE STATIC AUDIT ====="

cd /opt/ai-defense-manager

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")
targets = [
    "services/wazuh_relay.py",
    "services/event_sanitizer.py",
    "services/event_service.py",
    "services/ai_analysis.py",
    "schemas/security_event.py",
    "schemas/action.py",
]

keywords = (
    "alert", "event", "sanitize", "normal", "valid", "analy",
    "process", "save", "insert", "persist", "transform",
    "schema", "model", "proposal", "action"
)

for relative in targets:
    path = root / relative
    print(f"\n--- {relative} ---")
    if not path.is_file():
        print("FILE=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print("AST_PARSE=FAILED", type(exc).__name__)
        continue

    print("AST_PARSE=PASS")

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [arg.arg for arg in node.args.args]
            print(
                f"FUNCTION line={node.lineno} "
                f"name={node.name} args={args}"
            )
        elif isinstance(node, ast.ClassDef):
            print(f"CLASS line={node.lineno} name={node.name}")
            for child in node.body:
                if isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    args = [arg.arg for arg in child.args.args]
                    print(
                        f"  METHOD line={child.lineno} "
                        f"name={child.name} args={args}"
                    )

    print("RELEVANT_CALLS:")
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            if isinstance(func, ast.Name):
                name = func.id
            elif isinstance(func, ast.Attribute):
                name = func.attr
            else:
                continue
            if any(word in name.lower() for word in keywords):
                print(f"  line={node.lineno} call={name}")

print("\n--- Service and schema file inventory ---")
for folder in (root / "services", root / "schemas"):
    if folder.is_dir():
        print(f"[{folder.name}]")
        for path in sorted(folder.glob("*.py")):
            print(path.name)

print("\nSOURCE_MODIFIED=NO")
print("DATABASE_REQUESTED=NO")
print("OLLAMA_REQUESTED=NO")
print("LIVE_ALERTS_REQUESTED=NO")
PY
