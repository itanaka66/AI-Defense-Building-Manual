# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 2: Building the Judgment
# Section: 2.3 Handling Allow Rules Correctly
# Run on: LXC401
# Script 5 of chapter 2 in this part

python3 -c '
from pathlib import Path
p=Path("/usr/local/libexec/firewall-executor")
s=p.read_text()
start="""        def classify_candidate_drop(rule):
"""
end="""        candidate_drop_rule = None if any(value is None for value in candidate_results) else any(candidate_results)
"""
i=s.find(start)
j=s.find(end,i)
if i<0 or j<0 or s.find(start,i+1)>=0:
    raise SystemExit("classifier_block_not_unique")
j+=len(end)
new="""        def classify_candidate_drop(rule):
            if not isinstance(rule, dict) or rule.get("family") != "inet" or rule.get("table") != "filter" or rule.get("chain") != "input":
                return None
            expr = rule.get("expr")
            if not isinstance(expr, list) or not expr:
                return None
            has_target = False
            verdict = None
            for index, statement in enumerate(expr):
                if not isinstance(statement, dict) or len(statement) != 1:
                    return None
                if "match" in statement:
                    match = statement["match"]
                    if not isinstance(match, dict) or set(match) != {"op", "left", "right"}:
                        return None
                    left = match["left"]
                    if not isinstance(left, dict):
                        return None
                    payload = left.get("payload")
                    if payload is not None and not isinstance(payload, dict):
                        return None
                    if payload == {"protocol": "ip", "field": "saddr"} and match["right"] == "@dynamic_block_v4":
                        if match["op"] not in ("==", "in"):
                            return None
                        has_target = True
                elif any(key in statement for key in ("accept", "drop", "return", "continue", "jump", "goto")):
                    key = next(iter(statement))
                    value = statement[key]
                    if key in ("accept", "drop", "return", "continue"):
                        if value is not None:
                            return None
                    elif not isinstance(value, dict) or not isinstance(value.get("target"), str) or not value["target"]:
                        return None
                    if verdict is not None or index != len(expr) - 1:
                        return None
                    verdict = key
                else:
                    return None
            return bool(has_target and verdict == "drop")
        candidate_results = [classify_candidate_drop(rule) for rule in input_rules]
        candidate_drop_rule = None if any(value is None for value in candidate_results) else any(candidate_results)
"""
p.write_text(s[:i]+new+s[j:])
print("known_verdict_handling=added")
print("unknown_statement=fail_closed")
'
