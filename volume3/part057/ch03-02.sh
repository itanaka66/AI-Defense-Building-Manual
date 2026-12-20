# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 57 — Chapter 3: Testing in an Independent Environment
# Section: 3.2 Checking Route Registration
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API ROUTE AUTH DEPENDENCY INSPECTION ====="

./venv/bin/python - <<'PY'
from app.main import app

TARGETS = {
    ("/api/v1/wazuh/events", "GET"),
    ("/api/v1/analysis", "POST"),
    ("/api/v1/wazuh/analyze", "POST"),
    ("/health", "GET"),
}

def inspect(dependant, depth=0):
    for dep in dependant.dependencies:
        call = getattr(dep, "call", None)
        name = getattr(call, "__qualname__", repr(call))
        module = getattr(call, "__module__", "")
        print("  " * depth + f"DEPENDENCY={module}.{name}")

        closure = getattr(call, "__closure__", None) or ()
        for cell in closure:
            try:
                value = cell.cell_contents
            except ValueError:
                continue
            if isinstance(value, (str, int, bool)):
                print("  " * (depth + 1) + f"CLOSURE_VALUE={value!r}")

        inspect(dep, depth + 1)

for route in app.routes:
    path = getattr(route, "path", None)
    methods = getattr(route, "methods", set()) or set()

    for method in sorted(methods):
        if (path, method) not in TARGETS:
            continue

        print(f"\nROUTE={method} {path}")
        inspect(route.dependant)

print("\n===== ROUTER SOURCE DECORATORS =====")
for filename in ("app/api/analysis.py", "app/api/wazuh.py"):
    print(f"\n--- {filename} ---")
    lines = open(filename, encoding="utf-8").read().splitlines()
    for i, line in enumerate(lines):
        if "@router." in line:
            start = max(0, i - 1)
            end = min(len(lines), i + 9)
            for n in range(start, end):
                print(f"{n + 1:4}: {lines[n]}")
            print()

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("SOURCE_CHANGED=NO")
print("SERVICE_RESTARTED=NO")
PY
