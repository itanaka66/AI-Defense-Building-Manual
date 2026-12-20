# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 167 — Chapter 1: Building the CLI
# Section: 1.2 Writing the CLI
# Run on: VM 230
# Script 2 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path

p = Path("app/cli/firewall_authorization_transport.py")
if p.exists():
    raise SystemExit("Refusing to overwrite existing CLI")

p.write_text('''"""Run one firewall authorization outbox transport pass."""

import argparse
import fcntl
import json
from pathlib import Path

from app.services.firewall_authorization_transport import (
    send_pending_authorizations,
)


LOCK_PATH = Path("/run/lock/ai-defense-firewall-authorization-transport.lock")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db-path", required=True, type=Path)
    parser.add_argument("--limit", type=int, default=10)
    args = parser.parse_args()

    if not args.db_path.is_file():
        parser.error("Database file does not exist")
    if not 1 <= args.limit <= 100:
        parser.error("--limit must be between 1 and 100")

    try:
        with LOCK_PATH.open("a", encoding="ascii") as lock_file:
            try:
                fcntl.flock(lock_file.fileno(), fcntl.LOCK_EX | fcntl.LOCK_NB)
            except BlockingIOError:
                print(json.dumps({"status": "already_running"}, ensure_ascii=False))
                return 0

            result = send_pending_authorizations(limit=args.limit)
    except OSError:
        print(json.dumps({"status": "worker_error"}, ensure_ascii=False))
        return 2

    result["status"] = "ok" if result["failed"] == 0 else "partial_failure"
    print(json.dumps(result, ensure_ascii=False))
    return 0 if result["failed"] == 0 else 2


if __name__ == "__main__":
    raise SystemExit(main())
''', encoding="utf-8")
print(f"created: {p}")
PY
