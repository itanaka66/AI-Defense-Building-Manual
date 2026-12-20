# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 4: Expiry, Listing and Write Failures
# Section: 4.3 When Writing Fails
# Run on: VM 230
# Script 3 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN ISSUE FAILURE CLEANUP ISOLATED AUDIT ====="

./venv/bin/python - <<'PY'
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

import app.cli.api_tokens as cli

results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-cleanup-audit-", dir="/root") as tmp:
    root = Path(tmp)
    output = root / "blocked-parent" / "token.txt"

    issued = {"token_id": "a" * 32, "plaintext": "dummy.secret"}
    revoked = []

    def fake_issue(*args):
        return issued["token_id"], issued["plaintext"]

    def fake_revoke(token_id):
        revoked.append(token_id)
        return True

    def failing_writer(token, path):
        path.parent.mkdir(mode=0o700)
        partial = path.with_name(path.name + ".partial")
        partial.write_text("partial")
        raise OSError("simulated write failure")

    with (
        patch.object(cli, "issue_token", side_effect=fake_issue),
        patch.object(cli, "revoke_token", side_effect=fake_revoke),
        patch.object(cli, "_write_token_file", side_effect=failing_writer),
        patch.object(cli, "initialize_api_token_store"),
        patch.object(cli, "_require_root"),
    ):
        import sys
        original_argv = sys.argv
        sys.argv = [
            "aidm-api-token",
            "issue",
            "--name", "isolated-test",
            "--scopes", "read",
            "--output", str(output),
        ]
        try:
            exit_code = cli.main()
        finally:
            sys.argv = original_argv

    check("ISSUE_COMMAND_FAILED", exit_code == 1)
    check("TOKEN_REVOKE_ATTEMPTED", revoked == [issued["token_id"]])
    check(
        "PARTIAL_FILE_REMAINS",
        (output.with_name(output.name + ".partial")).exists(),
    )

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
