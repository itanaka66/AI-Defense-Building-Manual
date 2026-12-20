# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 185 — Chapter 2: A Temporary Verify-Only Operation
# Section: 2.2 Adding verify_only
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 -c '
from pathlib import Path
p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
marker = "    elif action == \"authorize\":\n"
block = """    elif action == "verify_only":
        if set(request) != {"action", "token"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)

        token = request["token"]
        if not isinstance(token, str):
            output({"ok": False, "error": "invalid_token"}, 2)
        try:
            token_bytes = token.encode("utf-8")
        except UnicodeEncodeError:
            output({"ok": False, "error": "invalid_token"}, 2)
        if not token_bytes or len(token_bytes) > MAX_INPUT:
            output({"ok": False, "error": "invalid_token"}, 2)

        try:
            import hashlib
            from firewall_authorization import verify_token, AuthorizationError, FIELDS, canonical_json
            payload = verify_token(token_bytes)
            digest = hashlib.sha256(canonical_json({key: payload[key] for key in FIELDS})).hexdigest()
        except AuthorizationError:
            output({"ok": False, "error": "authorization_verification_failed"}, 2)
        except Exception:
            output({"ok": False, "error": "authorization_verifier_error"}, 4)

        output({
            "ok": True, "action": "verify_only", "verified": True,
            "operation_id": payload["operation_id"],
            "request_digest": digest, "mutated": False,
        })

"""
if s.count(marker) != 1:
    raise SystemExit("ABORT: expected unique authorize insertion point")
if s.count("    elif action == \"verify_only\":") != 0:
    raise SystemExit("ABORT: verify_only already exists")
p.write_text(s.replace(marker, block + marker, 1))
print("verify_only_inserted=PASS")
'
