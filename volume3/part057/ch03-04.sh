# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.2 Checking Route Registration
# Run on: VM 230
# Script 4 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: EFFECTIVE ROUTE AUTH DEPENDENCY AUDIT ====="

./venv/bin/python - <<'PY'
from app.main import app

EXPECTED = {
    ("/api/v1/wazuh/events", "GET"): "read",
    ("/api/v1/analysis", "POST"): "analyze",
    ("/api/v1/wazuh/analyze", "POST"): "analyze",
}

def dependency_tree(dependant, depth=0):
    result = []
    for dep in dependant.dependencies:
        call = getattr(dep, "call", None)
        name = getattr(call, "__qualname__", repr(call))
        module = getattr(call, "__module__", "")
        closure_values = []

        for cell in getattr(call, "__closure__", None) or ():
            try:
                value = cell.cell_contents
            except ValueError:
                continue
            if isinstance(value, str):
                closure_values.append(value)

        result.append((name, module, closure_values))
        result.extend(dependency_tree(dep, depth + 1))
    return result

effective = {}

for branch in app.router.routes:
    if hasattr(branch, "effective_route_contexts"):
        for context in branch.effective_route_contexts():
            route = context.original_route
            for method in getattr(route, "methods", set()) or set():
                effective[(context.path_format, method)] = route

for key, expected_scope in EXPECTED.items():
    route = effective.get(key)
    print(f"\nROUTE={key[1]} {key[0]}")

    if route is None:
        print("ROUTE_FOUND=NO")
        continue

    print("ROUTE_FOUND=YES")
    tree = dependency_tree(route.dependant)

    for name, module, closure_values in tree:
        print(f"DEPENDENCY={module}.{name}")
        print("CLOSURE_VALUES=", closure_values)

    matching = any(
        name == "require_scope.<locals>.dependency"
        and expected_scope in closure_values
        for name, module, closure_values in tree
    )
    print("EXPECTED_SCOPE=", expected_scope)
    print("SCOPE_DEPENDENCY_FOUND=", "YES" if matching else "NO")

print("\n--- HEALTH ROUTE ---")
health = next(
    (
        route for route in app.routes
        if getattr(route, "path", None) == "/health"
    ),
    None,
)
print("HEALTH_ROUTE_FOUND=", health is not None)
if health is not None:
    print("HEALTH_DEPENDENCY_COUNT=", len(health.dependant.dependencies))

print("\nPRODUCTION_DATABASE_ACCESSED=NO")
print("SOURCE_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
