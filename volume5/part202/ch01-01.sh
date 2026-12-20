# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 202 — Chapter 1: Failure Judgment in the Authorization Command
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python -c '
import ast
import difflib
from pathlib import Path

p = Path("app/cli/firewall_authorization_transport.py")
s = p.read_text()
old_status = "    result[\"status\"] = \"ok\" if result[\"failed\"] == 0 else \"partial_failure\""
new_status = "    has_failures = any(result[key] > 0 for key in (\"failed\", \"unknown\", \"expired\"))\n    result[\"status\"] = \"partial_failure\" if has_failures else \"ok\""
old_return = "    return 0 if result[\"failed\"] == 0 else 2"
new_return = "    return 2 if has_failures else 0"
if s.count(old_status) != 1 or s.count(old_return) != 1:
    raise SystemExit("ABORT: replacement target count mismatch")
updated = s.replace(old_status, new_status).replace(old_return, new_return)
ast.parse(updated)
backup = Path("backups/authorization-cli-fail-closed-20261216")
backup.mkdir(parents=True, exist_ok=False)
(backup / p.name).write_text(s)
p.write_text(updated)
ast.parse(p.read_text())
print("BACKUP:", backup / p.name)
print("AST_VALIDATION: PASS")
print("".join(difflib.unified_diff(s.splitlines(True), updated.splitlines(True), fromfile="before", tofile="after")))
'
