# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 2: Adding the authorize Operation
# Section: 2.2 Adding the Operation
# Run on: LXC401
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()
marker = '    else:\n        output({"ok": False, "error": "unsupported_action"}, 2)\n'
assert s.count(marker) == 1

branch = '''    elif action == "authorize":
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
            from firewall_authorization import verify_token, AuthorizationError
            from firewall_authorization_db import (
                register_authorization,
                AuthorizationRegistrationError,
            )
            payload = verify_token(token_bytes)
        except AuthorizationError:
            output({"ok": False, "error": "authorization_verification_failed"}, 2)
        except Exception:
            output({"ok": False, "error": "authorization_verifier_unavailable"}, 4)

        try:
            result = register_authorization(payload)
        except AuthorizationRegistrationError:
            output({"ok": False, "error": "authorization_registration_rejected"}, 2)
        except Exception:
            output({"ok": False, "error": "authorization_registration_failed"}, 4)

        output({
            "ok": True,
            "action": "authorize",
            "operation_id": result["operation_id"],
            "status": result["status"],
            "expires_at": result["expires_at"],
            "request_digest": result["request_digest"],
            "mutated": False,
        })

''' + marker

p.write_text(s.replace(marker, branch))
PY
