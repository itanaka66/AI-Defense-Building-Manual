# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 236 — Chapter 1: Comment Type
# Run on: LXC401
# Script 4 of chapter 1 in this part

sudo python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall_inspect_snapshot.py")
s = p.read_text()
needle = '''        ):
            if candidate.get("comment") == "ai-defense-dynamic-block":
'''
replacement = '''        ):
            if "comment" in candidate and not isinstance(candidate["comment"], str):
                raise FirewallError("nft_snapshot_rule_invalid")
            if candidate.get("comment") == "ai-defense-dynamic-block":
'''
if s.count(needle) != 1:
    raise SystemExit("Expected unique insertion point not found; no changes made")
p.write_text(s.replace(needle, replacement))
print("COMMENT_TYPE_VALIDATION_ADDED")
PY
