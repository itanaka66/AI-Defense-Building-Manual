# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 3: Modules and Data Flow
# Section: 3.3 Dependencies
# Run on: VM 230
# Script 3 of chapter 3 in this part

echo "===== AI DEFENSE MANAGER MODULE DEPENDENCY MAP ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app")

if not root.is_dir():
    print("APP_DIRECTORY_NOT_FOUND")
else:
    for path in sorted(root.rglob("*.py")):
        try:
            tree = ast.parse(path.read_text(encoding="utf-8"))
        except Exception as exc:
            print(f"PARSE_ERROR={path.relative_to(root)}:{type(exc).__name__}")
            continue

        rel = path.relative_to(root)
        definitions = []
        imports = set()
        calls = set()
        routes = []

        for node in ast.walk(tree):
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef, ast.ClassDef)):
                if node.name not in definitions:
                    definitions.append(node.name)

            if isinstance(node, ast.ImportFrom) and node.module:
                if node.module.startswith(("api", "schemas", "services", "core")):
                    imports.add(node.module)

            if isinstance(node, ast.Call):
                func = node.func
                name = func.attr if isinstance(func, ast.Attribute) else (
                    func.id if isinstance(func, ast.Name) else ""
                )
                if any(x in name.lower() for x in (
                    "wazuh", "analysis", "history", "ollama",
                    "sqlite", "database", "client", "request"
                )):
                    calls.add(name)

            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
                for decorator in node.decorator_list:
                    if isinstance(decorator, ast.Call):
                        func = decorator.func
                        name = func.attr if isinstance(func, ast.Attribute) else (
                            func.id if isinstance(func, ast.Name) else ""
                        )
                        if name in ("get", "post", "put", "delete", "patch"):
                            if decorator.args and isinstance(decorator.args[0], ast.Constant):
                                routes.append(f"{name.upper()} {decorator.args[0].value}")

        if definitions or imports or calls or routes:
            print(f"\nMODULE={rel}")
            if definitions:
                print("DEFINITIONS=" + ",".join(definitions))
            if imports:
                print("LOCAL_IMPORTS=" + ",".join(sorted(imports)))
            if calls:
                print("RELEVANT_CALLS=" + ",".join(sorted(calls)))
            if routes:
                print("ROUTES=" + ",".join(routes))

print("\nSOURCE_CODE_DISPLAYED=NO")
print("SQL_TEXT_DISPLAYED=NO")
print("ENVIRONMENT_VARIABLES_DISPLAYED=NO")
print("CREDENTIALS_DISPLAYED=NO")
PY
