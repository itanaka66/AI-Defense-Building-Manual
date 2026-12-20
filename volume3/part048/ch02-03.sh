# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 2: Checking the Test Environment
# Section: 2.3 The Current Classification and Summary
# Run on: VM 230
# Script 3 of chapter 2 in this part

echo "===== EXISTING TRANSFORMATION EXPRESSION AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

def show_assignments(relative, function_name, selected):
    path = root / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))

    for node in tree.body:
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if node.name != function_name:
            continue

        print(f"\nMODULE={relative} FUNCTION={function_name}")

        for child in ast.walk(node):
            if not isinstance(child, ast.Assign):
                continue

            names = [
                target.id for target in child.targets
                if isinstance(target, ast.Name)
            ]

            for name in names:
                if name not in selected:
                    continue
                try:
                    expression = ast.unparse(child.value)
                except Exception:
                    expression = "UNAVAILABLE"
                print(f"{name} = {expression[:300]}")

            if "category_map" in names and isinstance(child.value, ast.Dict):
                print("CATEGORY_MAP_ENTRIES:")
                for key, value in zip(child.value.keys, child.value.values):
                    try:
                        print(
                            "  "
                            + repr(ast.literal_eval(key))
                            + " -> "
                            + repr(ast.literal_eval(value))
                        )
                    except Exception:
                        print("  NON_LITERAL_ENTRY")

        for child in ast.walk(node):
            if isinstance(child, ast.Return):
                try:
                    expression = ast.unparse(child.value) if child.value else "None"
                except Exception:
                    expression = "UNAVAILABLE"
                print(f"RETURN={expression[:300]}")

show_assignments(
    "services/wazuh_relay.py",
    "_severity",
    {"level"},
)

show_assignments(
    "services/wazuh_relay.py",
    "_convert_alert",
    {
        "timestamp", "level", "rule_id", "description",
        "agent_id", "agent_name", "location", "decoder",
        "observed_at", "raw_category", "category_map",
        "category", "summary",
    },
)

print("\nRAW_ALERT_VALUES_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
