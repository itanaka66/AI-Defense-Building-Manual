# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 163 — Chapter 2: Adding the authorize Operation
# Section: 2.3 Separating Load Failures from Verification Failures
# Run on: LXC401
# Script 4 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

p = Path("/usr/local/libexec/firewall-executor")
s = p.read_text()

old = '''        try:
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
'''

new = '''        try:
            from firewall_authorization import verify_token, AuthorizationError
            from firewall_authorization_db import (
                register_authorization,
                AuthorizationRegistrationError,
            )
        except Exception:
            output({"ok": False, "error": "authorization_service_unavailable"}, 4)

        try:
            payload = verify_token(token_bytes)
        except AuthorizationError:
            output({"ok": False, "error": "authorization_verification_failed"}, 2)
        except Exception:
            output({"ok": False, "error": "authorization_verifier_error"}, 4)

        try:
            result = register_authorization(payload)
        except AuthorizationRegistrationError:
            output({"ok": False, "error": "authorization_registration_rejected"}, 2)
        except Exception:
            output({"ok": False, "error": "authorization_registration_failed"}, 4)
'''

assert s.count(old) == 1
p.write_text(s.replace(old, new))
PY
