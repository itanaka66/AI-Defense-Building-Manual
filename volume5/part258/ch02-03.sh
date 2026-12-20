# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 258 — Chapter 2: Changing the Three Files
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast

path = Path("tests/test_defense_policy_agent.py")
source = path.read_text()
old = '''                target_ip=None,
                ttl_seconds=300,
            ),
            request,
            correlation,
'''
new = '''                target_ip=None,
                ttl_seconds=300,
                evidence_event_ids=[event.event_id for event in request.events],
            ),
            request,
            correlation,
'''
count = source.count(old)
if count != 2:
    raise SystemExit(f"ABORT: expected 2 test cases, found {count}")
updated = source.replace(old, new)
ast.parse(updated, filename=str(path))
path.write_text(updated)
print("UPDATED: test evidence IDs")
print("AST_PARSE_PASS")
PY
./venv/bin/python -m unittest tests.test_ai_analysis_payload tests.test_defense_policy_agent tests.test_analysis_approval_authorization_e2e -v
