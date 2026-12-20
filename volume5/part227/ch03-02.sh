# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 227 — Chapter 3: Replacing How inspect Reads
# Section: 3.1 Values When the Set Is Absent
# Run on: LXC401
# Script 2 of chapter 3 in this part

python3 -c 'from pathlib import Path; p=Path("/usr/local/libexec/firewall-executor"); s=p.read_text(); old="""            firewall_state = "set_present" if snapshot["set_present"] else "set_absent"
            signed_inspect_output({
                "authorization": record,
                **inspection_state,
                "firewall_state": firewall_state,
                "set_membership": snapshot["membership"],
                "candidate_drop_rule": snapshot["rule_present"],
                "effective_blocked": None,
                "remaining_seconds": snapshot["remaining_seconds"],
                "snapshot": snapshot,
            })
"""; new="""            firewall_state = "set_present" if snapshot["set_present"] else "set_absent"
            fields = {
                "authorization": record,
                **inspection_state,
                "firewall_state": firewall_state,
                "effective_blocked": None,
                "snapshot": snapshot,
            }
            if snapshot["set_present"]:
                active_membership = (
                    snapshot["remaining_seconds"] is not None
                    and snapshot["remaining_seconds"] > 0
                )
                snapshot["membership"] = active_membership
                fields.update({
                    "set_membership": active_membership,
                    "candidate_drop_rule": snapshot["rule_present"],
                    "remaining_seconds": snapshot["remaining_seconds"],
                })
            else:
                fields.update({
                    "set_membership": False,
                    "candidate_drop_rule": None,
                })
            signed_inspect_output(fields)
"""; assert s.count(old)==1, "expected Inspect block not found exactly once"; p.write_text(s.replace(old,new))'
