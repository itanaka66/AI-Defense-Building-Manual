# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 169 — Chapter 3: Adding lookup to the Executor
# Section: 3.1 Adding the Operation
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()

assert 'elif action == "authorize":' in s
assert 'elif action == "lookup":' not in s

anchor = '    elif action == "authorize":\n'
block = '''    elif action == "lookup":
        if set(request) != {"action", "operation_id", "request_digest"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)

        operation_id = request["operation_id"]
        request_digest = request["request_digest"]

        try:
            from firewall_authorization_db import (
                lookup_authorization,
                AuthorizationRegistrationError,
            )
        except Exception:
            output({"ok": False, "error": "authorization_service_unavailable"}, 4)

        try:
            result = lookup_authorization(operation_id, request_digest)
        except AuthorizationRegistrationError:
            output({"ok": False, "error": "lookup_rejected"}, 2)
        except Exception:
            output({"ok": False, "error": "lookup_failed"}, 4)

        if result is None:
            output({
                "ok": False,
                "action": "lookup",
                "error": "not_found",
                "mutated": False,
            })

        output({
            "ok": True,
            "action": "lookup",
            "operation_id": result["operation_id"],
            "status": result["status"],
            "expires_at": result["expires_at"],
            "request_digest": result["request_digest"],
            "authorization_jti": result["authorization_jti"],
            "mutated": False,
        })

'''
s = s.replace(anchor, block + anchor, 1)
compile(s, str(p), "exec")
p.write_text(s)
print("UPDATED: read-only lookup action added to executor")
PY
