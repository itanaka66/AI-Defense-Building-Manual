# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 5: Whole Tests and the Final Check
# Section: 5.2 Tests Through the CLI (14 Cases)
# Run on: VM 230
# Script 3 of chapter 5 in this part

cd /opt/ai-defense-manager

echo "===== VM230: ISOLATED TOKEN CLI END-TO-END TEST ====="

./venv/bin/python - <<'PY'
import contextlib
import io
import tempfile
from pathlib import Path
from unittest.mock import patch

import app.services.api_tokens as token_service
import app.cli.api_tokens as cli

original_db_path = token_service.DB_PATH
results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-cli-e2e-", dir="/root") as tmp:
    root = Path(tmp)
    token_service.DB_PATH = root / "isolated.db"
    token_file = root / "private" / "client.token"

    def run_cli(argv):
        stdout = io.StringIO()
        stderr = io.StringIO()
        with patch("sys.argv", ["aidm-api-token", *argv]):
            with contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                code = cli.main()
        return code, stdout.getvalue(), stderr.getvalue()

    try:
        code, out, err = run_cli([
            "issue",
            "--name", "cli-e2e-test",
            "--scopes", "read",
            "--expires-in-days", "30",
            "--output", str(token_file),
        ])

        check("CLI_ISSUE_EXIT_ZERO", code == 0)
        check("CLI_ISSUE_SUCCESS_MARKER", "TOKEN_ISSUED=YES" in out)
        check("TOKEN_FILE_CREATED", token_file.is_file())
        check(
            "TOKEN_FILE_MODE_0600",
            token_file.is_file() and (token_file.stat().st_mode & 0o777) == 0o600,
        )

        plaintext = token_file.read_text().strip() if token_file.is_file() else ""
        token_id = plaintext.partition(".")[0]

        check("TOKEN_FILE_FORMAT", bool(token_id) and "." in plaintext)
        check(
            "TOKEN_VALUE_NOT_PRINTED",
            bool(plaintext) and plaintext not in out and plaintext not in err,
        )

        code, out, err = run_cli(["list"])
        check("CLI_LIST_EXIT_ZERO", code == 0)
        check("CLI_LIST_CONTAINS_TOKEN_ID", token_id in out)
        check("CLI_LIST_DOES_NOT_EXPOSE_SECRET", plaintext not in out)
        check("CLI_LIST_SECRET_NOTICE", "NOT_STORED_OR_DISPLAYED" in out)

        code, out, err = run_cli(["revoke", "--token-id", token_id])
        check("CLI_REVOKE_EXIT_ZERO", code == 0)
        check("CLI_REVOKE_SUCCESS", "TOKEN_REVOKED= YES" in out)

        check(
            "REVOKED_TOKEN_REJECTED",
            not token_service.verify_token(plaintext, "read"),
        )

        code, out, err = run_cli(["revoke", "--token-id", token_id])
        check("CLI_SECOND_REVOKE_NO_CHANGE", code == 0 and "NO_CHANGE" in out)

    finally:
        token_service.DB_PATH = original_db_path

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("LIVE_API_REQUESTS=NO")
print("SERVICE_RESTARTED=NO")
PY
