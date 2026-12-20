# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 2: Multiple Verdicts
# Run on: LXC401
# Script 4 of chapter 2 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
s = p.read_text()
needle = '''            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
'''
replacement = '''            if not isinstance(candidate.get("expr"), list):
                raise FirewallError("nft_snapshot_rule_invalid")
            verdict_count = sum(
                1 for expression in candidate["expr"]
                if isinstance(expression, dict)
                and len(expression) == 1
                and next(iter(expression)) in {"accept", "drop"}
            )
            if verdict_count > 1:
                raise FirewallError("nft_snapshot_rule_invalid")
            for expression in candidate["expr"]:
'''
if s.count(needle) != 1:
    raise SystemExit("Expected unique insertion point not found; no changes made")
p.write_text(s.replace(needle, replacement))
print("MULTIPLE_VERDICT_VALIDATION_ADDED")
PY
