# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.3 Input/Output Types and Validation
# Run on: VM 230
# Script 7 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager/app/schemas")
targets = {
    "security_event.py": {"require_timezone", "validate_ip_address"},
    "analysis_proposal.py": {"validate_action_constraints"},
    "action.py": {"validate_action"},
}

print("===== VM230: SECURITY VALIDATOR IMPLEMENTATION =====")

for filename, wanted in targets.items():
    path = root / filename
    source = path.read_text(encoding="utf-8")
    lines = source.splitlines()
    tree = ast.parse(source)

    print(f"\n--- {filename} ---")
    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and node.name in wanted:
            start = node.lineno
            end = node.end_lineno
            print(f"\n[{node.name}: lines {start}-{end}]")
            for number in range(start, end + 1):
                print(f"{number:4}: {lines[number - 1]}")

print("\nVALIDATOR_CODE_ONLY=YES")
print("DATABASE_CONTENT_READ=NO")
print("FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
