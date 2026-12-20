# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 222 — Chapter 1: Changing inspect
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall-executor-test")
s = p.read_text()
old = '''NFT = "/usr/sbin/nft"
MAX_INPUT = 4096
'''
new = '''NFT = "/usr/sbin/nft"
MAX_INPUT = 4096
INSPECT_PRIVATE_KEY_FILE = "/etc/firewall-executor/inspect-ed25519.pem"
INSPECT_KEY_ID = "lxc401-inspect-ed25519-v1"
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: constants anchor mismatch")
s = s.replace(old, new)

old = '''    elif action == "inspect":
        if set(request) != {"action", "operation_id", "request_digest"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)
'''
new = '''    elif action == "inspect":
        if set(request) != {"action", "operation_id", "request_digest", "claim_id", "nonce"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)
        if (
            not isinstance(request["claim_id"], str)
            or not request["claim_id"]
            or not isinstance(request["nonce"], str)
            or __import__("re").fullmatch(r"[0-9a-f]{64}", request["nonce"]) is None
        ):
            output({"ok": False, "error": "invalid_inspect_binding"}, 2)
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: inspect request anchor mismatch")
s = s.replace(old, new)

old = '''        if record is None:
            output({"ok": False, "action": "inspect", "error": "not_found", "mutated": False})

        current = int(__import__("time").time())
'''
new = '''        if record is None:
            output({"ok": False, "action": "inspect", "error": "not_found", "mutated": False})
        claim_record = record.get("claim")
        if (
            not isinstance(claim_record, dict)
            or claim_record.get("claim_id") != request["claim_id"]
        ):
            output({"ok": False, "action": "inspect", "error": "claim_binding_mismatch", "mutated": False})

        current = int(__import__("time").time())
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: claim binding anchor mismatch")
s = s.replace(old, new)

old = '''        output({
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
new = '''        payload = {
            "operation_id": request["operation_id"],
            "request_digest": request["request_digest"],
            "claim_id": request["claim_id"],
            "nonce": request["nonce"],
            "issued_at": int(__import__("time").time()),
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
        }
        try:
            from firewall_inspect_signing import load_private_key, create_envelope
            signing_key = load_private_key(INSPECT_PRIVATE_KEY_FILE)
            evidence = create_envelope(payload, signing_key, INSPECT_KEY_ID)
        except Exception:
            output({"ok": False, "action": "inspect", "error": "inspect_signing_failed", "mutated": False}, 4)

        output({
            "ok": True,
            "action": "inspect",
            "evidence": evidence,
            "mutated": False,
        })
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: inspect response anchor mismatch")
s = s.replace(old, new)

p.write_text(s)
print("updated")
PY
