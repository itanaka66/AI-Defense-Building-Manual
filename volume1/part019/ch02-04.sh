# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 2: Sending Only Six Fields to the LLM
# Section: 2.3 Checking in the Code
# Run on: ai-defense-manager VM 230 (root)
# Script 4 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import json
from pathlib import Path

source = Path("app/services/ai_analysis.py").read_text(encoding="utf-8")
tree = ast.parse(source)

expected = {
    "event_id",
    "observed_at",
    "severity",
    "rule_id",
    "event_category",
    "event_summary",
}

found = set()
for node in ast.walk(tree):
    if isinstance(node, ast.Dict):
        for key in node.keys:
            if isinstance(key, ast.Constant) and isinstance(key.value, str):
                if key.value in expected:
                    found.add(key.value)

assert found == expected, f"Unexpected allowlist: {found}"
assert "request.model_dump(mode=\"json\")" not in source
assert '"analysis_context"' not in source
assert '"agent_name"' not in source
assert '"agent_id"' not in source
assert '"source_ip"' not in source
assert '"destination_ip"' not in source
assert '"rule_description"' not in source

print("LLM_EVENT_FIELDS:", ", ".join(sorted(found)))
print("EXCLUDED_FIELDS_CHECK: OK")
print("LLM_PAYLOAD_ALLOWLIST_TEST: OK")
PY
