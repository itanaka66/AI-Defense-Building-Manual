# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 197 — Chapter 1: Adding claim_lookup to the Executor
# Section: 1.3 Fixing the Order of Checks
# Run on: LXC401
# Script 4 of chapter 1 in this part

python3 -c '
from pathlib import Path
import ast
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
old = """        claim = record.get("claim")
        if (not isinstance(record, dict) or record.get("operation_id") != request["operation_id"] or record.get("request_digest") != request["request_digest"] or not isinstance(record.get("ip"), str) or type(record.get("expires_at")) is not int or not isinstance(record.get("status"), str)):
"""
new = """        if not isinstance(record, dict):
            output({"ok": False, "error": "claim_lookup_result_invalid", "database_mutated": False, "firewall_mutated": False}, 4)
        claim = record.get("claim")
        if (record.get("operation_id") != request["operation_id"] or record.get("request_digest") != request["request_digest"] or not isinstance(record.get("ip"), str) or type(record.get("expires_at")) is not int or not isinstance(record.get("status"), str)):
"""
assert s.count(old) == 1, "expected exactly one validation block"
candidate = s.replace(old, new, 1)
ast.parse(candidate)
tmp = p.with_suffix(".tmp")
tmp.write_text(candidate)
ast.parse(tmp.read_text())
tmp.chmod(p.stat().st_mode)
tmp.replace(p)
print("VALIDATION_ORDER_FIXED")
'
