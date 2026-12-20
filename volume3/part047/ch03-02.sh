# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 3: Modules and Data Flow
# Section: 3.2 Internal Structure
# Run on: VM 230
# Script 2 of chapter 3 in this part

echo "===== AI DEFENSE MANAGER INTERNAL STRUCTURE ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

files = [
    "api/analysis.py",
    "api/wazuh.py",
    "services/analysis_history.py",
    "schemas/security_event.py",
    "schemas/wazuh.py",
    "schemas/analysis.py",
]

interesting_calls = {
    "connect", "execute", "executemany", "commit", "rollback",
    "fetchone", "fetchall", "get_alerts", "get_agents",
    "analyze", "create_analysis", "save", "load",
}

for relative in files:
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
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
            print(f"DEFINITION={type(node).__name__}:{node.name}:LINE={node.lineno}")

    modules = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Import):
            modules.update(alias.name.split(".")[0] for alias in node.names)
        elif isinstance(node, ast.ImportFrom) and node.module:
            modules.add(node.module.split(".")[0])

    selected = sorted(
        m for m in modules
        if m in {
            "sqlite3", "sqlalchemy", "psycopg", "asyncpg",
            "requests", "httpx", "wazuh", "json", "pydantic"
        }
    )
    print("RELEVANT_MODULES=" + ",".join(selected))

    calls = set()
    for node in ast.walk(tree):
        if isinstance(node, ast.Call):
            func = node.func
            if isinstance(func, ast.Name):
                name = func.id
            elif isinstance(func, ast.Attribute):
                name = func.attr
            else:
                continue

            if name in interesting_calls:
                calls.add(name)

    print("RELEVANT_CALL_NAMES=" + ",".join(sorted(calls)))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("SQL_TEXT_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
