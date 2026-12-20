# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 53 — Chapter 2: APIs, Storage and Exposure
# Section: 2.1 From the API to Analysis and Storage
# Run on: VM 230
# Script 1 of chapter 2 in this part

echo "===== VM230: API TO ANALYSIS AND ACTION FLOW AUDIT ====="

cd /opt/ai-defense-manager

echo
echo "--- API/router file inventory ---"
find app -maxdepth 4 -type f -name '*.py' -print | sort

echo
echo "--- Route decorators and relevant service calls ---"
python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")
keywords = (
    "fetch_wazuh_events",
    "analyze_events",
    "save_analysis",
    "initialize_database",
    "action",
    "approval",
    "execute",
    "gateway",
    "rollback",
)

for path in sorted(root.rglob("*.py")):
    try:
        source = path.read_text(encoding="utf-8")
        tree = ast.parse(source)
    except Exception:
        continue

    matches = []
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            calls = []
            for child in ast.walk(node):
                if isinstance(child, ast.Call):
                    func = child.func
                    name = (
                        func.id if isinstance(func, ast.Name)
                        else func.attr if isinstance(func, ast.Attribute)
                        else ""
                    )
                    if any(k in name.lower() for k in keywords):
                        calls.append(name)
            decorators = []
            for dec in node.decorator_list:
                try:
                    decorators.append(ast.unparse(dec))
                except Exception:
                    pass
            if calls or decorators:
                matches.append((
                    node.lineno, node.name, decorators, sorted(set(calls))
                ))

    if matches:
        print(f"\n--- {path.relative_to(root)} ---")
        for line, name, decorators, calls in matches:
            print(f"line={line} function={name}")
            for dec in decorators:
                print(f"  ROUTE_OR_DECORATOR={dec}")
            if calls:
                print(f"  RELEVANT_CALLS={calls}")

print("\nSOURCE_MODIFIED=NO")
print("DATABASE_REQUESTED=NO")
print("OLLAMA_REQUESTED=NO")
print("LIVE_ALERTS_REQUESTED=NO")
PY

echo
echo "--- Analysis history: remaining save logic ---"
nl -ba app/services/analysis_history.py | sed -n '185,360p'

echo
echo "--- Main application entrypoint ---"
if [ -f app/main.py ]; then
    nl -ba app/main.py | sed -n '1,240p'
else
    echo "app/main.py not found"
fi

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
