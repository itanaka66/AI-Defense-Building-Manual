# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 2: Looking at the Right's Expiry
# Section: 2.2 Adding It to inspect
# Run on: LXC401
# Script 3 of chapter 2 in this part

python3 -c '
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()

anchor = """        if record is None:
            output({"ok": False, "action": "inspect", "error": "not_found", "mutated": False})
        try:
            result = subprocess.run"""
replacement = """        if record is None:
            output({"ok": False, "action": "inspect", "error": "not_found", "mutated": False})

        current = int(__import__("time").time())
        expires_at = record.get("expires_at")
        if record.get("status") == "expired" or (type(expires_at) is int and expires_at <= current):
            authorization_state = "expired"
        elif record.get("status") == "authorized" and type(expires_at) is int and expires_at > current:
            authorization_state = "active"
        else:
            authorization_state = "invalid"

        claim = record.get("claim")
        if claim is None:
            claim_state = "unclaimed"
        elif not isinstance(claim, dict):
            claim_state = "invalid"
        else:
            claimed_at = claim.get("claimed_at")
            lease_expires_at = claim.get("lease_expires_at")
            if type(claimed_at) is not int or type(lease_expires_at) is not int or claimed_at > current or lease_expires_at <= claimed_at:
                claim_state = "invalid"
            elif lease_expires_at <= current:
                claim_state = "expired"
            else:
                claim_state = "active"

        inspection_state = {"authorization_state": authorization_state, "claim_state": claim_state}
        try:
            result = subprocess.run"""
assert s.count(anchor) == 1, "inspect insertion anchor mismatch"
start = s.index("    elif action == \"inspect\":")
end = s.index("    else:\n        output({\"ok\": False, \"error\": \"unsupported_action\"}", start)
part = s[start:end]
part = part.replace(anchor, replacement, 1)
assert part.count("\"authorization\": record,") == 3, "response anchor mismatch"
part = part.replace("\"authorization\": record,", "\"authorization\": record, **inspection_state,")
s = s[:start] + part + s[end:]
p.write_text(s)
print("inspect_claim_state_patch=APPLIED")
'
