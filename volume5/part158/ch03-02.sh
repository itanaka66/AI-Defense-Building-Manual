# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 158 — Chapter 3: Fixing the Tests
# Section: 3.2 Mocks in the HTTP Tests
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import shutil

files = [
    Path("tests/test_action_approval.py"),
    Path("tests/test_action_approval_principal.py"),
]

old = '            "proposal_id": self.proposal_id,\n            "decision":'
new = '            "proposal_id": self.proposal_id,\n            "approval_id": str(uuid4()),\n            "audit_id": "1",\n            "decision":'

for p in files:
    s = p.read_text()
    count = s.count(old)
    if count != 3:
        raise SystemExit(f"PATCH_ABORTED: {p}: expected 3 matches, found {count}")

for p in files:
    backup = p.with_name(p.name + ".pre-approval-response-20261212")
    shutil.copy2(p, backup)
    p.write_text(p.read_text().replace(old, new))

print("HTTP_TEST_MOCKS_PATCHED: 6")
for p in files:
    print(f"BACKUP={p.name}.pre-approval-response-20261212")
PY
