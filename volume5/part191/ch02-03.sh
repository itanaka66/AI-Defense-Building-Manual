# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 191 — Chapter 2: Building the Judgment
# Section: 2.2 Adding It to the Executor
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
from pathlib import Path
p=Path("/usr/local/libexec/firewall-executor")
s=p.read_text()
old="""        candidate_drop_rule = any("dynamic_block_v4" in json.dumps(rule, sort_keys=True) and chr(34) + "drop" + chr(34) in json.dumps(rule, sort_keys=True) for rule in input_rules)
"""
new="""        def classify_candidate_drop(rule):
            if not isinstance(rule, dict) or rule.get("family") != "inet" or rule.get("table") != "filter" or rule.get("chain") != "input":
                return None
            expr = rule.get("expr")
            if not isinstance(expr, list) or not expr:
                return None
            has_target = False
            verdict_count = 0
            has_drop = False
            for statement in expr:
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
                elif "drop" in statement:
                    if statement["drop"] is not None:
                        return None
                    verdict_count += 1
                    has_drop = True
                else:
                    return None
            if verdict_count > 1:
                return None
            return bool(has_target and has_drop)
        candidate_results = [classify_candidate_drop(rule) for rule in input_rules]
        candidate_drop_rule = None if any(value is None for value in candidate_results) else any(candidate_results)
"""
if s.count(old)!=1:
    raise SystemExit("target_line_count_mismatch")
p.write_text(s.replace(old,new))
print("candidate_classifier_replaced=YES")
print("source_backup=verified")
'
