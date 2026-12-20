# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 223 — Chapter 2: Checking with a Copy of the Production Executor
# Section: 2.2 Adding the Signature
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor-test/firewall-executor-inspect-signing")
s = p.read_text()

anchor = '''def unique_object(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError("duplicate JSON key")
        result[key] = value
    return result
'''

addition = '''

def signed_inspect_output(fields):
    import time
    from firewall_inspect_signing import load_private_key, create_envelope

    payload = {
        "operation_id": inspect_operation_id,
        "request_digest": inspect_request_digest,
        "claim_id": inspect_claim_id,
        "nonce": inspect_nonce,
        "issued_at": int(time.time()),
        **fields,
        "mutated": False,
    }
    key = load_private_key("/etc/firewall-executor/inspect-ed25519.pem")
    evidence = create_envelope(
        payload, key, "lxc401-inspect-ed25519-v1"
    )
    output({
        "ok": True,
        "action": "inspect",
        "evidence": evidence,
        "mutated": False,
    })
'''

if s.count(anchor) != 1:
    raise SystemExit("ABORT: helper insertion anchor mismatch")
s = s.replace(anchor, anchor + addition)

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
        import re
        if (
            not isinstance(request["operation_id"], str)
            or not isinstance(request["request_digest"], str)
            or re.fullmatch(r"[0-9a-f]{64}", request["request_digest"]) is None
            or not isinstance(request["claim_id"], str)
            or not request["claim_id"]
            or len(request["claim_id"]) > 256
            or not isinstance(request["nonce"], str)
            or re.fullmatch(r"[0-9a-f]{64}", request["nonce"]) is None
        ):
            output({"ok": False, "error": "invalid_inspect_request"}, 2)
        inspect_operation_id = request["operation_id"]
        inspect_request_digest = request["request_digest"]
        inspect_claim_id = request["claim_id"]
        inspect_nonce = request["nonce"]
'''
if s.count(old) != 1:
    raise SystemExit("ABORT: inspect request anchor mismatch")
s = s.replace(old, new)

claim_anchor = '''        claim = record.get("claim")
        if claim is None:
            claim_state = "unclaimed"
'''
claim_new = '''        claim = record.get("claim")
        if not isinstance(claim, dict) or claim.get("claim_id") != inspect_claim_id:
            output({"ok": False, "action": "inspect", "error": "claim_binding_mismatch", "mutated": False}, 4)
        if claim is None:
            claim_state = "unclaimed"
'''
if s.count(claim_anchor) != 1:
    raise SystemExit("ABORT: claim validation anchor mismatch")
s = s.replace(claim_anchor, claim_new)

replacements = [
('''            output({"ok": True, "action": "inspect", "authorization": record, **inspection_state, "firewall_state": "unavailable", "set_membership": None, "candidate_drop_rule": None, "effective_blocked": None, "mutated": False})''',
 '''            signed_inspect_output({"authorization": record, **inspection_state, "firewall_state": "unavailable", "set_membership": None, "candidate_drop_rule": None, "effective_blocked": None})'''),
('''                output({"ok": True, "action": "inspect", "authorization": record, **inspection_state, "firewall_state": "set_absent", "set_membership": False, "candidate_drop_rule": None, "effective_blocked": None, "mutated": False})''',
 '''                signed_inspect_output({"authorization": record, **inspection_state, "firewall_state": "set_absent", "set_membership": False, "candidate_drop_rule": None, "effective_blocked": None})'''),
('''        output({"ok": True, "action": "inspect", "authorization": record, **inspection_state, "firewall_state": "set_present", "set_membership": set_membership, "candidate_drop_rule": candidate_drop_rule, "effective_blocked": None, "remaining_seconds": remaining, "mutated": False})''',
 '''        signed_inspect_output({"authorization": record, **inspection_state, "firewall_state": "set_present", "set_membership": set_membership, "candidate_drop_rule": candidate_drop_rule, "effective_blocked": None, "remaining_seconds": remaining})'''),
]
for old, new in replacements:
    if s.count(old) != 1:
        raise SystemExit("ABORT: success response anchor mismatch")
    s = s.replace(old, new)

p.write_text(s)
print("UPDATED:", p)
PY
