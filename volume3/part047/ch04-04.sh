# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 4: The Current Conversion
# Section: 4.4 Severity and Classification Mapping
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== EXISTING CATEGORY / SEVERITY MAPPING AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/wazuh_relay.py")
tree = ast.parse(path.read_text(encoding="utf-8"))

for node in tree.body:
    if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
        continue

    if node.name not in ("_severity", "_convert_alert"):
        continue

    print(f"\nFUNCTION={node.name}")

    for child in ast.walk(node):
        if isinstance(child, ast.Assign):
            for target in child.targets:
                if not isinstance(target, ast.Name):
                    continue

                if target.id not in ("category_map",):
                    continue

                print(f"  CONSTANT_MAP={target.id}")

                if isinstance(child.value, ast.Dict):
                    for key, value in zip(child.value.keys, child.value.values):
                        try:
                            k = ast.literal_eval(key)
                            v = ast.literal_eval(value)
                            print(f"    {k!r} -> {v!r}")
                        except Exception:
                            print("    NON_LITERAL_ENTRY=YES")

        elif isinstance(child, ast.Match):
            print("  MATCH_STATEMENT=YES")

        elif isinstance(child, ast.Compare):
            try:
                expression = ast.unparse(child)
            except Exception:
                continue

            if any(term in expression.lower() for term in ("level", "severity")):
                print(f"  COMPARISON={expression[:180]}")

print("\nALERT_VALUES_DISPLAYED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
