# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 216 — Chapter 6: Replacing inspect
# Run on: LXC401
# Script 2 of chapter 6 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall-executor-test")
s = p.read_text()
start_marker = '        try:\n            from firewall_nftables import inspect_installation_state, inspect_block_details, FirewallError\n'
end_marker = '    else:\n        output({"ok": False, "error": "unsupported_action"}, 2)'
start = s.index(start_marker)
end = s.index(end_marker, start)

replacement = '''        try:
            from firewall_nftables import inspect_snapshot, FirewallError
        except Exception:
            output({"ok": False, "action": "inspect", "error": "nft_inspection_module_unavailable", "mutated": False}, 4)
        try:
            snapshot = inspect_snapshot(record["ip"])
            required = {
                "snapshot_id", "captured_at", "raw_sha256", "target_ip",
                "installed", "set_present", "set_attributes", "rule_present",
                "rule_handle", "rule_ruleset_array_position",
                "established_ruleset_array_position", "membership",
                "remaining_seconds", "effective_blocked", "mutated",
            }
            if not isinstance(snapshot, dict) or set(snapshot) != required:
                raise RuntimeError("invalid_snapshot_result")
            if (
                snapshot["target_ip"] != record["ip"]
                or not isinstance(snapshot["snapshot_id"], str) or not snapshot["snapshot_id"]
                or not isinstance(snapshot["captured_at"], str) or not snapshot["captured_at"]
                or not isinstance(snapshot["raw_sha256"], str)
                or __import__("re").fullmatch(r"[0-9a-f]{64}", snapshot["raw_sha256"]) is None
                or type(snapshot["installed"]) is not bool
                or type(snapshot["set_present"]) is not bool
                or type(snapshot["rule_present"]) is not bool
                or type(snapshot["membership"]) is not bool
                or snapshot["installed"] != (snapshot["set_present"] and snapshot["rule_present"])
                or snapshot["set_present"] != snapshot["rule_present"]
                or snapshot["effective_blocked"] is not None
                or snapshot["mutated"] is not False
            ):
                raise RuntimeError("invalid_snapshot_result")
            for key in ("rule_handle", "rule_ruleset_array_position", "established_ruleset_array_position"):
                if snapshot[key] is not None and (type(snapshot[key]) is not int or snapshot[key] < 0):
                    raise RuntimeError("invalid_snapshot_position")
            remaining = snapshot["remaining_seconds"]
            if snapshot["membership"]:
                if not snapshot["installed"] or type(remaining) is not int or remaining < 0:
                    raise RuntimeError("invalid_snapshot_membership")
            elif remaining is not None:
                raise RuntimeError("inconsistent_snapshot_expiry")
            if snapshot["installed"] and (
                type(snapshot["rule_handle"]) is not int
                or type(snapshot["rule_ruleset_array_position"]) is not int
                or type(snapshot["established_ruleset_array_position"]) is not int
            ):
                raise RuntimeError("invalid_installed_snapshot")
        except FirewallError as exc:
            code = str(exc) or "nft_inspection_failed"
            output({"ok": False, "action": "inspect", "error": code, "mutated": False}, 4)
        except Exception:
            output({"ok": False, "action": "inspect", "error": "nft_inspection_failed", "mutated": False}, 4)

        output({
            "ok": True,
            "action": "inspect",
            "authorization": record,
            **inspection_state,
            "firewall_state": "installed" if snapshot["installed"] else "set_absent",
            "set_membership": snapshot["membership"],
            "candidate_drop_rule": snapshot["rule_present"],
            "effective_blocked": None,
            "remaining_seconds": snapshot["remaining_seconds"],
            "snapshot_id": snapshot["snapshot_id"],
            "captured_at": snapshot["captured_at"],
            "raw_sha256": snapshot["raw_sha256"],
            "rule_handle": snapshot["rule_handle"],
            "rule_ruleset_array_position": snapshot["rule_ruleset_array_position"],
            "established_ruleset_array_position": snapshot["established_ruleset_array_position"],
            "mutated": False,
        })
'''
p.write_text(s[:start] + replacement + s[end:])
print("CLI_INSPECT_SOURCE_UPDATED")
PY
