# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 1: Adding inspect
# Section: 1.3 Making the Blocking Judgment Conservative
# Run on: LXC401
# Script 3 of chapter 1 in this part

python3 -c '
from pathlib import Path
import py_compile
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
backup = Path("/usr/local/libexec/firewall-executor.pre-inspect-conservative")
if not backup.exists():
    backup.write_bytes(p.read_bytes())
lines = s.splitlines()
changes = {
    263: "            output({\"ok\": True, \"action\": \"inspect\", \"authorization\": record, \"firewall_state\": \"unavailable\", \"set_membership\": None, \"candidate_drop_rule\": None, \"effective_blocked\": None, \"mutated\": False})",
    268: "                output({\"ok\": True, \"action\": \"inspect\", \"authorization\": record, \"firewall_state\": \"set_absent\", \"set_membership\": False, \"candidate_drop_rule\": None, \"effective_blocked\": None, \"mutated\": False})",
    291: "        candidate_drop_rule = any(\"dynamic_block_v4\" in json.dumps(rule, sort_keys=True) and chr(34) + \"drop\" + chr(34) in json.dumps(rule, sort_keys=True) for rule in input_rules)",
    292: "        output({\"ok\": True, \"action\": \"inspect\", \"authorization\": record, \"firewall_state\": \"set_present\", \"set_membership\": set_membership, \"candidate_drop_rule\": candidate_drop_rule, \"effective_blocked\": None, \"remaining_seconds\": remaining, \"mutated\": False})"
}
for n, expected in [(263, "blocked"), (268, "blocked"), (291, "drop_rule_present"), (292, "drop_rule_present")]:
    if n > len(lines) or expected not in lines[n-1]:
        raise SystemExit("line_check_failed:" + str(n))
for n, replacement in changes.items():
    lines[n-1] = replacement
updated = "\n".join(lines) + "\n"
compile(updated, str(p), "exec")
p.write_text(updated)
py_compile.compile(str(p), doraise=True)
print("backup_created=PASS")
print("inspect_result_conservative=PASS")
print("effective_blocked_always_null=PASS")
print("python_syntax=PASS")
'
