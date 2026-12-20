# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 47 — Chapter 5: Preparing Before the Change
# Section: 5.1 Tests and Version Control
# Run on: VM 230
# Script 1 of chapter 5 in this part

echo "===== AI DEFENSE MANAGER TEST INVENTORY ====="

python3 - <<'PY'
import ast
from pathlib import Path

root = Path("/opt/ai-defense-manager")

test_dirs = [
    root / "tests",
    root / "app" / "tests",
]

found = set()

for directory in test_dirs:
    if not directory.is_dir():
        continue

    for path in sorted(directory.rglob("test_*.py")):
        found.add(path)

for path in sorted(found):
    print(f"\nTEST_FILE={path.relative_to(root)}")

    try:
        tree = ast.parse(path.read_text(encoding="utf-8"))
    except Exception as exc:
        print(f"PARSE_ERROR={type(exc).__name__}")
        continue

    for node in ast.walk(tree):
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            if node.name.startswith("test_"):
                print(f"  TEST={node.name}")

                names = set()
                for child in ast.walk(node):
                    if isinstance(child, ast.Name):
                        names.add(child.id)
                    elif isinstance(child, ast.Attribute):
                        names.add(child.attr)

                relevant = sorted(
                    name for name in names
                    if any(term in name.lower() for term in (
                        "wazuh", "severity", "category", "analysis",
                        "event", "sanitize", "proposal", "payload",
                        "uuid", "ollama"
                    ))
                )
                if relevant:
                    print("    REFERENCES=" + ",".join(relevant))

print(f"\nTEST_FILE_COUNT={len(found)}")
print("TESTS_EXECUTED=NO")
print("SOURCE_CODE_DISPLAYED=NO")
print("DATABASE_ACCESSED=NO")
print("FILES_MODIFIED=NO")
PY

echo
echo "===== PROJECT VERSION CONTROL STATUS ====="
if git -C /opt/ai-defense-manager rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    git -C /opt/ai-defense-manager status --short
else
    echo "GIT_REPOSITORY=NO"
fi
