# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 4: The Current Conversion
# Section: 4.1 Input and Output Fields
# Run on: VM 230
# Script 1 of chapter 4 in this part

echo "===== WAZUH INPUT / AI OUTPUT FIELD AUDIT ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "services/wazuh_relay.py": ["_convert_alert"],
    "services/ai_analysis.py": ["analyze_events"],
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
        if not isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            continue
        if node.name not in wanted:
            continue

        print(f"\nFUNCTION={node.name}")

        for child in ast.walk(node):
            if isinstance(child, ast.Subscript):
                value = child.value
                base = (
                    ast.unparse(value)
                    if isinstance(value, (ast.Name, ast.Attribute))
                    else "complex"
                )
                key = child.slice
                if isinstance(key, ast.Constant) and isinstance(key.value, str):
                    print(f"  INPUT_KEY={base}[{key.value!r}]")

            elif isinstance(child, ast.Call):
                func = child.func
                name = (
                    func.attr if isinstance(func, ast.Attribute)
                    else func.id if isinstance(func, ast.Name)
                    else "dynamic"
                )

                if name in (
                    "SecurityEvent", "sanitize_event_summary",
                    "model_dump", "dumps", "post", "json"
                ):
                    print(f"  CALL={name}")
                    for keyword in child.keywords:
                        if keyword.arg:
                            try:
                                expression = ast.unparse(keyword.value)
                            except Exception:
                                expression = "unavailable"
                            print(
                                f"    ARG={keyword.arg} "
                                f"EXPRESSION={expression[:180]}"
                            )

            elif isinstance(child, ast.Dict):
                keys = []
                for key in child.keys:
                    if isinstance(key, ast.Constant) and isinstance(key.value, str):
                        keys.append(key.value)
                if keys:
                    print("  DICT_KEYS=" + ",".join(keys))

print("\nALERT_VALUES_DISPLAYED=NO")
print("TOKENS_OR_CREDENTIALS_DISPLAYED=NO")
print("SOURCE_FILES_MODIFIED=NO")
print("DATABASE_ACCESSED=NO")
PY
