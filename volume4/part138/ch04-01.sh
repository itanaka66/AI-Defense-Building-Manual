# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 138 — Chapter 4: Duplicates in the Notification Worker Tests
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: identify auto-collected tests and functions outside classes in the notification worker tests
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'import ast; p="/var/tmp/ai-defense-manager-shadow/tests/test_notification_worker.py"; t=ast.parse(open(p).read()); print("Top-level test functions:", [n.name for n in t.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and n.name.startswith("test_")]); print("Test methods in TestCase classes:", [(c.name, [n.name for n in c.body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and n.name.startswith("test_")]) for c in t.body if isinstance(c, ast.ClassDef)])'
