# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.4 The Flow of Model Queries
# Run on: VM 230
# Script 9 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

base = Path("/opt/ai-defense-manager/app")
targets = [
    ("services/ai_analysis.py", "_analyze_events_unlimited"),
    ("services/ai_analysis.py", "analyze_events"),
    ("api/analysis.py", "create_analysis"),
    ("api/wazuh.py", "analyze_wazuh_events"),
]

def dotted(node):
    if isinstance(node, ast.Name):
        return node.id
    if isinstance(node, ast.Attribute):
        return dotted(node.value) + "." + node.attr
    return type(node).__name__

print("===== VM230: MODEL REQUEST AND RESPONSE FLOW =====")

for relative, function_name in targets:
    path = base / relative
    tree = ast.parse(path.read_text(encoding="utf-8"))
    fn = next(
        (n for n in ast.walk(tree)
         if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef))
         and n.name == function_name),
        None
    )

    print(f"\n--- {relative}:{function_name} ---")
    if fn is None:
        print("FUNCTION_NOT_FOUND")
        continue

    for node in ast.walk(fn):
        if isinstance(node, ast.Call):
            keywords = [kw.arg for kw in node.keywords if kw.arg]
            print(f"CALL {dotted(node.func)}"
                  + (f" | keyword_args={','.join(keywords)}" if keywords else ""))

        elif isinstance(node, ast.Dict):
            keys = []
            for key in node.keys:
                if isinstance(key, ast.Constant) and isinstance(key.value, str):
                    keys.append(key.value)
                else:
                    keys.append("<dynamic>")
            if keys:
                print("DICT_KEYS:", ", ".join(keys))

        elif isinstance(node, ast.Attribute):
            if isinstance(node.value, ast.Name) and node.value.id == "settings":
                print("SETTING_REFERENCE:", node.attr)

        elif isinstance(node, ast.Compare):
            print("COMPARISON_OPERATOR:", ", ".join(type(op).__name__ for op in node.ops))

print("\nPROMPT_TEXT_DISPLAYED=NO")
print("URL_OR_SETTING_VALUES_DISPLAYED=NO")
print("SECRETS_READ=NO")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
