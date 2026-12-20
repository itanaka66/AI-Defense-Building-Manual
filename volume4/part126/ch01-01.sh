# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 126 — Chapter 1: Restoring the Production Tests
# Section: 1.1 Restoring and Merging
# Run on: VM 230
# Script 1 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: restore the 12 existing tests from production to the shadow and merge them with the new tests
# Changes: only 2 shadow test files; production read-only

cd /var/tmp/ai-defense-manager-shadow || exit 1

cp -a tests/test_notification_worker.py /var/tmp/test_notification_worker.py.before_test_merge
cp -a tests/test_notification_outbox.py /var/tmp/test_notification_outbox.py.before_test_merge

python3 - <<'PY'
import ast
from pathlib import Path

shadow = Path("/var/tmp/ai-defense-manager-shadow")
prod = Path("/opt/ai-defense-manager")

def parse(path):
    source = path.read_text()
    return source, ast.parse(source)

def main_guard_index(source):
    marker = "\n\nif __name__"
    index = source.rfind(marker)
    if index < 0:
        raise RuntimeError("unittest main guard not found")
    return index

# Worker: retain all Production methods, append new Shadow methods.
name = "tests/test_notification_worker.py"
prod_source, prod_tree = parse(prod / name)
shadow_source, shadow_tree = parse(shadow / name)

def class_node(tree, class_name):
    matches = [
        n for n in tree.body
        if isinstance(n, ast.ClassDef) and n.name == class_name
    ]
    if len(matches) != 1:
        raise RuntimeError(f"{class_name}: expected exactly one class")
    return matches[0]

prod_class = class_node(prod_tree, "TestNotificationWorker")
shadow_class = class_node(shadow_tree, "TestNotificationWorker")

existing = {
    n.name for n in prod_class.body
    if isinstance(n, ast.FunctionDef) and n.name.startswith("test_")
}
additions = [
    ast.get_source_segment(shadow_source, n)
    for n in shadow_class.body
    if isinstance(n, ast.FunctionDef)
    and n.name.startswith("test_")
    and n.name not in existing
]
if not additions:
    raise RuntimeError("No new Worker tests to merge")

worker_import = "from app.services import notification_worker, notification_outbox\n"
if worker_import not in prod_source:
    prod_source = prod_source.replace(
        "from unittest.mock import patch\n",
        "from unittest.mock import patch\n" + worker_import,
        1,
    )

idx = main_guard_index(prod_source)
prod_source = (
    prod_source[:idx]
    + "\n\n"
    + "\n\n".join(additions)
    + prod_source[idx:]
)
(shadow / name).write_text(prod_source)

# Outbox: retain Production test class and append Shadow's new test classes.
name = "tests/test_notification_outbox.py"
prod_source, prod_tree = parse(prod / name)
shadow_source, shadow_tree = parse(shadow / name)

new_classes = [
    ast.get_source_segment(shadow_source, n)
    for n in shadow_tree.body
    if isinstance(n, ast.ClassDef)
    and n.name.startswith("TestNotificationOutbox")
]
if not new_classes:
    raise RuntimeError("No new Outbox test classes to merge")

outbox_import = "from app.services import notification_outbox\n"
if outbox_import not in prod_source:
    insert_after = "from pathlib import Path\n"
    if insert_after not in prod_source:
        raise RuntimeError("Could not find Outbox import insertion point")
    prod_source = prod_source.replace(
        insert_after, insert_after + outbox_import, 1
    )

idx = main_guard_index(prod_source)
prod_source = (
    prod_source[:idx]
    + "\n\n"
    + "\n\n".join(new_classes)
    + prod_source[idx:]
)
(shadow / name).write_text(prod_source)

print("EXISTING_PRODUCTION_TESTS_RESTORED_IN_SHADOW")
PY

echo
echo "===== Worker focused tests ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_worker -v || exit 1

echo
echo "===== Outbox focused tests ====="
runuser -u ai-defense -- /opt/ai-defense-manager/venv/bin/python -m unittest \
  tests.test_notification_outbox -v
