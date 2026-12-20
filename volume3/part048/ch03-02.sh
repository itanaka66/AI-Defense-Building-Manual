# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 3: Designing the Classification
# Section: 3.2 Classification and Schema Compatibility
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== CATEGORY AND SCHEMA COMPATIBILITY AUDIT ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

targets = {
    "schemas/security_event.py": [
        "SecurityEvent",
        "event_category",
        "source",
    ],
    "services/wazuh_relay.py": [
        "_convert_alert",
        "category_map",
        "raw_category",
        "event_category",
    ],
    "services/ai_analysis.py": [
        "analyze_events",
        "event_category",
    ],
}

for relative, terms in targets.items():
    path = root / relative
    source = path.read_text(encoding="utf-8")
    tree = ast.parse(source)

    print(f"\n--- {relative} ---")

    for node in tree.body:
        if isinstance(node, ast.ClassDef) and node.name == "SecurityEvent":
            print("CLASS=SecurityEvent")
            for item in node.body:
                if isinstance(item, (ast.Assign, ast.AnnAssign)):
                    names = []
                    if isinstance(item, ast.Assign):
                        names = [
                            t.id for t in item.targets
                            if isinstance(t, ast.Name)
                        ]
                    elif isinstance(item.target, ast.Name):
                        names = [item.target.id]

                    if any(term in names for term in terms):
                        print(ast.unparse(item)[:500])

        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name in terms:
                print(f"\nFUNCTION={node.name}")
                print(ast.unparse(node)[:5000])

    for term in terms:
        if term == "event_category":
            print("EVENT_CATEGORY_LITERAL_OCCURRENCES:")
            for lineno, line in enumerate(source.splitlines(), 1):
                if "event_category" in line:
                    print(f"  LINE={lineno}: {line.strip()[:200]}")

print("\nSOURCE_EVENT_CONTENT_DISPLAYED=NO")
print("CONFIGURATION_VALUES_DISPLAYED=NO")
print("FILES_MODIFIED=NO")
PY
