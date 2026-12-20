# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 227 — Chapter 3: Replacing How inspect Reads
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/usr/local/libexec/firewall-executor")
source = path.read_text()
start = source.index('        inspection_state = {"authorization_state": authorization_state, "claim_state": claim_state}')
end = source.index('    else:\n        output({"ok": False, "error": "unsupported_action"}, 2)', start)

replacement = '''        inspection_state = {"authorization_state": authorization_state, "claim_state": claim_state}
        try:
            from firewall_inspect_snapshot import inspect_snapshot, FirewallError
            snapshot = inspect_snapshot(record["ip"])
            firewall_state = "set_present" if snapshot["set_present"] else "set_absent"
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
        except SystemExit:
            raise
        except Exception:
            output({"ok": False, "error": "nft_inspection_failed", "mutated": False}, 4)
'''
path.write_text(source[:start] + replacement + source[end:])
print("Inspect integration: written")
PY
