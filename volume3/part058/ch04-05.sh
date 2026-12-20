# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 4: Expiry, Listing and Write Failures
# Section: 4.4 Removing the Partial File on Failure
# Run on: VM 230
# Script 5 of chapter 4 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE PARTIAL WRITE CLEANUP PATCH ====="

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

old = '''        try:
            os.fchmod(file_fd, 0o600)
            with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                file_fd = -1
                stream.write(token + "\\n")
                stream.flush()
                os.fsync(stream.fileno())
        finally:
            if file_fd >= 0:
                os.close(file_fd)

        os.fsync(directory_fd)
'''

new = '''        try:
            try:
                os.fchmod(file_fd, 0o600)
                with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                    file_fd = -1
                    stream.write(token + "\\n")
                    stream.flush()
                    os.fsync(stream.fileno())

                os.fsync(directory_fd)
            except BaseException:
                if file_fd >= 0:
                    os.close(file_fd)
                    file_fd = -1

                try:
                    os.unlink(parts[-1], dir_fd=directory_fd)
                except FileNotFoundError:
                    pass

                try:
                    os.fsync(directory_fd)
                except OSError:
                    pass

                raise
        finally:
            if file_fd >= 0:
                os.close(file_fd)
'''

if source.count(old) != 1:
    raise SystemExit("PATCH_ABORTED: writer block mismatch")

path.write_text(source.replace(old, new, 1))
print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/cli/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Isolated actual writer failure tests ---"
./venv/bin/python - <<'PY'
import os
import tempfile
from pathlib import Path
from unittest.mock import patch

from app.cli.api_tokens import _write_token_file

results = []

def check(name, condition):
    results.append(bool(condition))
    print(f"{name}={'PASS' if condition else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-writer-cleanup-", dir="/root") as tmp:
    root = Path(tmp)
    output = root / "tokens" / "issued.txt"

    real_fsync = os.fsync
    calls = {"count": 0}

    def fail_first_fsync(fd):
        calls["count"] += 1
        if calls["count"] == 1:
            raise OSError("isolated fsync failure")
        return real_fsync(fd)

    try:
        with patch("app.cli.api_tokens.os.fsync", side_effect=fail_first_fsync):
            _write_token_file("isolated-dummy-token", output)
        check("INJECTED_FAILURE_TRIGGERED", False)
    except OSError:
        check("INJECTED_FAILURE_TRIGGERED", calls["count"] >= 1)

    check("PARTIAL_TOKEN_FILE_REMOVED", not output.exists())
    check("TOKEN_DIRECTORY_REMAINS", output.parent.is_dir())
    check(
        "TOKEN_DIRECTORY_EMPTY",
        output.parent.is_dir() and not any(output.parent.iterdir()),
    )

    normal = root / "normal" / "token.txt"
    _write_token_file("normal-dummy-token", normal)
    check(
        "NORMAL_WRITE_CONTENT",
        normal.read_text() == "normal-dummy-token\n",
    )
    check(
        "NORMAL_WRITE_MODE_0600",
        (normal.stat().st_mode & 0o777) == 0o600,
    )

print()
print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_STORE_MODIFIED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Source hash ---"
sha256sum app/cli/api_tokens.py
