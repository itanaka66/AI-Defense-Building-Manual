# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 217 — Chapter 3: Checking Jump Targets
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import json
import subprocess

r = subprocess.run(
    ["/usr/sbin/nft", "-j", "list", "ruleset"],
    capture_output=True, text=True, timeout=5, check=False
)
if r.returncode:
    raise SystemExit("NFT_READ_FAILED")
data = json.loads(r.stdout)
items = data.get("nftables")
if not isinstance(items, list):
    raise SystemExit("NFT_JSON_INVALID")

for item in items:
    if not isinstance(item, dict):
        continue
    c = item.get("chain")
    if isinstance(c, dict) and c.get("family") == "inet" and c.get("table") == "filter":
        print("CHAIN", {k: c.get(k) for k in ("name", "handle", "type", "hook", "prio", "policy")})
    rule = item.get("rule")
    if isinstance(rule, dict) and rule.get("family") == "inet" and rule.get("table") == "filter":
        expr = rule.get("expr", [])
        verdicts = []
        for part in expr if isinstance(expr, list) else []:
            if isinstance(part, dict):
                for key in ("jump", "goto"):
                    if key in part:
                        verdicts.append({key: part[key]})
        print("RULE", rule.get("chain"), "handle", rule.get("handle"), "jump_goto", verdicts)
PY
