# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 218 — Chapter 3: Checking Inside match
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
import json
import subprocess

r = subprocess.run(
    ["/usr/sbin/nft", "-j", "list", "ruleset"],
    capture_output=True, text=True, timeout=10
)
if r.returncode != 0:
    raise SystemExit("NFT_READ_FAILED: " + r.stderr.strip())

data = json.loads(r.stdout)
for item in data.get("nftables", []):
    if not isinstance(item, dict) or not isinstance(item.get("rule"), dict):
        continue
    rule = item["rule"]
    if rule.get("family") != "inet" or rule.get("table") != "filter":
        continue
    for index, expression in enumerate(rule.get("expr", [])):
        if isinstance(expression, dict) and "match" in expression:
            match = expression["match"]
            print(json.dumps({
                "chain": rule.get("chain"),
                "handle": rule.get("handle"),
                "expr_index": index,
                "match_keys": sorted(match) if isinstance(match, dict) else None,
                "op": match.get("op") if isinstance(match, dict) else None,
                "left": match.get("left") if isinstance(match, dict) else None,
                "right": match.get("right") if isinstance(match, dict) else None,
            }, sort_keys=True))
print("MATCH_STRUCTURE_SCAN_PASS")
PY
