# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 175 — Chapter 3: Adding expire to the Executor
# Section: 3.1 Adding the Operation
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
from pathlib import Path
import shutil
p=Path("/usr/local/libexec/firewall-executor")
backup=Path("/usr/local/libexec/firewall-executor.pre-expire-action")
if backup.exists():
    raise SystemExit("ABORT: backup already exists")
s=p.read_text()
marker="    else:\n        output({\"ok\": False, \"error\": \"unsupported_action\"}, 2)\n"
block="""    elif action == "expire":
        if set(request) != {"action"}:
            output({"ok": False, "error": "unexpected_fields"}, 2)
        if __import__("os").geteuid() != 0:
            output({"ok": False, "error": "root_required"}, 3)

        try:
            from firewall_authorization_db import (
                expire_authorized,
                AuthorizationRegistrationError,
            )
        except Exception:
            output({"ok": False, "error": "authorization_service_unavailable"}, 4)

        try:
            expired_count = expire_authorized()
        except AuthorizationRegistrationError:
            output({"ok": False, "error": "expiration_rejected"}, 2)
        except Exception:
            output({"ok": False, "error": "expiration_failed"}, 4)

        if type(expired_count) is not int or expired_count < 0:
            output({"ok": False, "error": "expiration_result_invalid"}, 4)

        output({
            "ok": True,
            "action": "expire",
            "expired_count": expired_count,
            "database_mutated": expired_count > 0,
            "firewall_mutated": False,
        })

"""
if s.count(marker)!=1:
    raise SystemExit("ABORT: insertion marker mismatch")
shutil.copy2(p,backup)
p.write_text(s.replace(marker,block+marker))
print("BACKUP",backup)
print("UPDATED",p)
'
