# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 135 — Chapter 3: Extending the Migration Tests
# Run on: VM 230
# Script 8 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add the audit actor principal column to the recovery test fixture
# Changes: only the shadow's tests/test_execution_gateway.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

p = Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py")
s = p.read_text()

class_start = s.index("class TestExecutionRecoveryResolution")
next_class = s.find("\nclass ", class_start + 1)
if next_class == -1:
    next_class = len(s)

section = s[class_start:next_class]
old = """                target_id TEXT NOT NULL,
                reason TEXT
"""
new = """                target_id TEXT NOT NULL,
                reason TEXT,
                actor_principal_id TEXT
"""

if section.count(old) != 1:
    raise SystemExit(
        f"expected one audit_logs fixture in recovery test, found {section.count(old)}"
    )

section = section.replace(old, new, 1)
p.write_text(s[:class_start] + section + s[next_class:])
print("Recovery test fixture updated")
PY
