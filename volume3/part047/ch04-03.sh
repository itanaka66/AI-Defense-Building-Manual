# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 4: The Current Conversion
# Section: 4.3 How the Wazuh Fields Are Used
# Run on: VM 230
# Script 3 of chapter 4 in this part

echo "===== WAZUH RELAY FIELD ACCESS AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/wazuh_relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

wanted = {"_convert_alert", "fetch_wazuh_events"}

for node in tree.body:
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue
    if node.name not in wanted:
        continue

    print(f"\nFUNCTION={node.name}")

    for child in ast.walk(node):
        if isinstance(child, ast.Call):
            func = child.func
            name = (
                func.attr if isinstance(func, ast.Attribute)
                else func.id if isinstance(func, ast.Name)
                else ""
            )

            if name == "get":
                base = (
                    ast.unparse(func.value)
                    if isinstance(func, ast.Attribute)
                    else "unknown"
                )
                key = (
                    ast.literal_eval(child.args[0])
                    if child.args and isinstance(child.args[0], ast.Constant)
                    else "dynamic"
                )
                print(f"  GET_BASE={base} KEY={key!r}")

            elif name == "SecurityEvent":
                for keyword in child.keywords:
                    print(f"  SECURITY_EVENT_FIELD={keyword.arg}")

            elif name in ("json", "loads", "read_text"):
                print(f"  CALL={name}")

        elif isinstance(child, ast.Subscript):
            try:
                base = ast.unparse(child.value)
                key = ast.literal_eval(child.slice)
            except Exception:
                continue
            if isinstance(key, str):
                print(f"  SUBSCRIPT_BASE={base} KEY={key!r}")

print("\nALERT_VALUES_DISPLAYED=NO")
print("TOKEN_CONTENT_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
