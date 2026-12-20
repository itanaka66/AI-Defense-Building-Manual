# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 1: Restoring the Production Tests
# Section: 1.2 Fixing the Worker Tests
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: restore the 7 new worker tests to the shadow while keeping the existing 6
# Changes: only the shadow's tests/test_notification_worker.py

cd /var/tmp/ai-defense-manager-shadow || exit 1

python3 - <<'PY'
import ast
from pathlib import Path

current_path = Path("tests/test_notification_worker.py")
backup_path = Path("/var/tmp/test_notification_worker.py.before_test_merge")

current = current_path.read_text()
backup = backup_path.read_text()

current_tree = ast.parse(current)
backup_tree = ast.parse(backup)

def get_class(tree):
    found = [
        node for node in tree.body
        if isinstance(node, ast.ClassDef)
        and node.name == "TestNotificationWorker"
    ]
    if len(found) != 1:
        raise RuntimeError("TestNotificationWorker class count is not 1")
    return found[0]

current_class = get_class(current_tree)
backup_class = get_class(backup_tree)

existing = {
    node.name for node in current_class.body
    if isinstance(node, ast.FunctionDef)
    and node.name.startswith("test_")
}

additions = []
for node in backup_class.body:
    if not isinstance(node, ast.FunctionDef):
        continue
    if not node.name.startswith("test_") or node.name in existing:
        continue

    start_line = min(
        [node.lineno] + [d.lineno for d in node.decorator_list]
    )
    segment = "".join(
        backup.splitlines(keepends=True)[start_line - 1:node.end_lineno]
    )
    additions.append(segment)

if len(additions) != 7:
    raise RuntimeError(
        f"Expected 7 new methods, found {len(additions)}; no changes made"
    )

lines = current.splitlines(keepends=True)
insert_at = current_class.end_lineno
addition_text = "\n" + "\n".join(additions) + "\n"
lines.insert(insert_at, addition_text)

updated = "".join(lines)
updated_tree = ast.parse(updated)
updated_class = get_class(updated_tree)

names = [
    node.name for node in updated_class.body
    if isinstance(node, ast.FunctionDef)
    and node.name.startswith("test_")
]

if len(names) != 13 or len(set(names)) != 13:
    raise RuntimeError("Post-merge test count/uniqueness check failed")

current_path.write_text(updated)
print("WORKER_TESTS_RESTORED")
print(f"Worker test methods: {len(names)}")
for name in names:
    print(name)
PY
