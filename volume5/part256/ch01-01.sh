# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 256 — Chapter 1: The Command
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && set -eu && cat > /tmp/firewall_inspect_worker.py.new <<'PY'
import argparse
import fcntl
import json
from pathlib import Path

from app.services.firewall_claim_transport import (
    TEST_SSH_CONFIG,
    inspect_claimed_without_evidence,
)
from app.services.firewall_inspect_evidence import TEST_VERIFIER_CONFIG

LOCK_PATH = Path("/run/lock/ai-defense-firewall-inspect-worker.lock")


def main(argv=None) -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db-path", required=True, type=Path)
    parser.add_argument("--limit", type=int, default=1)
    parser.add_argument(
        "--ssh-profile",
        choices=("production", "test"),
        default="production",
    )
    args = parser.parse_args(argv)
    if not args.db_path.is_file():
        parser.error("Database file does not exist")
    if not 1 <= args.limit <= 100:
        parser.error("--limit must be between 1 and 100")

    worker_options = (
        {}
        if args.ssh_profile == "production"
        else {
            "ssh_config": TEST_SSH_CONFIG,
            "verifier_config": TEST_VERIFIER_CONFIG,
        }
    )

    try:
        with LOCK_PATH.open("a", encoding="ascii") as lock_file:
            try:
                fcntl.flock(
                    lock_file.fileno(),
                    fcntl.LOCK_EX | fcntl.LOCK_NB,
                )
            except BlockingIOError:
                print(json.dumps({"status": "already_running"}))
                return 0

            try:
                result = inspect_claimed_without_evidence(
                    limit=args.limit,
                    db_path=args.db_path,
                    **worker_options,
                )
            except Exception:
                result = {"status": "worker_error"}
    except OSError:
        print(json.dumps({"status": "worker_error"}))
        return 2

    failed = (
        result.get("status") == "worker_error"
        or any(
            result.get(field, 0) > 0
            for field in ("failed", "expired", "blocked", "unknown")
        )
    )
    output = {
        "status": "partial_failure" if failed else "ok",
        "worker": result,
    }
    print(json.dumps(output, ensure_ascii=False, sort_keys=True))
    return 2 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
PY
./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path

source = Path("/tmp/firewall_inspect_worker.py.new")
ast.parse(source.read_text(encoding="utf-8"))
target = Path("app/cli/firewall_inspect_worker.py")
if target.exists():
    raise SystemExit("REFUSING_TO_OVERWRITE_EXISTING_CLI")
backup = target.with_name(target.name + ".bak-before-production")
if backup.exists():
    raise SystemExit("BACKUP_ALREADY_EXISTS")
os.replace(source, target)
print("INSPECT_WORKER_CLI_CREATED")
print("AST_PARSE_PASS")
PY
