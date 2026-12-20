# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 3: Modules and Data Flow
# Section: 3.4 Masking, Retrieval and Analysis
# Run on: VM 230
# Script 4 of chapter 3 in this part

echo "===== SANITIZER / RELAY / ANALYSIS INTERFACE AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = [
    "services/event_sanitizer.py",
    "services/wazuh_relay.py",
    "services/ai_analysis.py",
    "schemas/security_event.py",
    "schemas/action.py",
    "schemas/analysis_proposal.py",
    "core/config.py",
]

def annotation(node):
    if node is None:
        return "unspecified"
    try:
        result = ast.unparse(node)
        return result[:100]
    except Exception:
        return "unavailable"

for relative in targets:
    path = root / relative
    print(f"\nFILE={relative}")

    if not path.is_file():
        print("STATUS=NOT_FOUND")
        continue

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            args = [
                arg.arg for arg in (
                    node.args.posonlyargs
                    + node.args.args
                    + node.args.kwonlyargs
                )
            ]
            print(
                f"FUNCTION={node.name} "
                f"ARGS={','.join(args)} "
                f"RETURN={annotation(node.returns)} "
                f"LINE={node.lineno}"
            )

        elif isinstance(node, ast.ClassDef):
            print(f"CLASS={node.name} LINE={node.lineno}")

            for child in node.body:
                if isinstance(child, ast.AnnAssign) and isinstance(child.target, ast.Name):
                    print(
                        f"  FIELD={child.target.id} "
                        f"TYPE={annotation(child.annotation)}"
                    )

                elif isinstance(child, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    if child.name.startswith("validate") or child.name.startswith("model_"):
                        print(f"  METHOD={child.name}")

    calls = set()
    imports = set()

    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            name = (
                func.attr if isinstance(func, ast.Attribute)
                else func.id if isinstance(func, ast.Name)
                else ""
            )
            if name:
                calls.add(name)

        elif isinstance(node, ast.ImportFrom) and node.module:
            if node.module.startswith(("services", "schemas", "core")):
                imports.add(node.module)

    print("LOCAL_IMPORTS=" + ",".join(sorted(imports)))
    print("CALL_NAMES=" + ",".join(sorted(calls)))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("FUNCTION_BODIES_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
