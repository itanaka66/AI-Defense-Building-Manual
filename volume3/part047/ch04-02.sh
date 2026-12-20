# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 4: The Current Conversion
# Section: 4.2 Event IDs
# Run on: VM 230
# Script 2 of chapter 4 in this part

echo "===== EVENT ID / WAZUH KEY / SANITIZER AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "services/wazuh_relay.py": ["_severity", "_convert_alert"],
    "services/event_sanitizer.py": ["sanitize_event_summary"],
    "schemas/security_event.py": [],
    "schemas/analysis_proposal.py": [],
}

for relative, wanted in targets.items():
    path = root / relative
    print(f"\nMODULE={relative}")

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
            if wanted and node.name not in wanted:
                continue

            print(f"\nFUNCTION={node.name}")

            for child in ast.walk(node):
                if isinstance(child, ast.Subscript):
                    try:
                        expression = ast.unparse(child)
                    except Exception:
                        expression = "unavailable"
                    print(f"  SUBSCRIPT={expression[:160]}")

                elif isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.attr if isinstance(func, ast.Attribute)
                        else func.id if isinstance(func, ast.Name)
                        else ""
                    )
                    if name in (
                        "UUID", "uuid4", "Field", "ip_address",
                        "sanitize_event_summary", "strip", "sub",
                        "SecurityEvent"
                    ):
                        print(f"  CALL={name}")

        elif isinstance(node, ast.ClassDef):
            print(f"\nCLASS={node.name}")
            for child in node.body:
                if isinstance(child, ast.AnnAssign):
                    if isinstance(child.target, ast.Name):
                        try:
                            default = (
                                ast.unparse(child.value)
                                if child.value is not None else "REQUIRED"
                            )
                        except Exception:
                            default = "UNAVAILABLE"
                        print(
                            f"  FIELD={child.target.id} "
                            f"DEFAULT={default[:100]}"
                        )

                elif isinstance(child, ast.FunctionDef):
                    print(f"  METHOD={child.name}")

print("\nEVENT_CONTENT_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
