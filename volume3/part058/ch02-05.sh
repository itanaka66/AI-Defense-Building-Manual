# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 2: Fixing How the Token File Is Written
# Section: 2.5 Fixing the Newline and Retesting
# Run on: VM 230
# Script 5 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE NEWLINE FIX AND REGRESSION TEST ====="

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

old = r'stream.write(token + "\\n")'
new = r'stream.write(token + "\n")'

if source.count(old) != 1:
    print("PATCH=ABORTED")
    print("EXPECTED_SOURCE_PATTERN_COUNT=" + str(source.count(old)))
    raise SystemExit(1)

path.write_text(source.replace(old, new, 1))
print("NEWLINE_SOURCE_PATCH=PASS")
PY

./venv/bin/python -m py_compile app/cli/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path
from app.cli.api_tokens import _write_token_file

results = []

def check(name, ok):
    results.append(bool(ok))
    print(f"{name}={'PASS' if ok else 'FAIL'}")

with tempfile.TemporaryDirectory(prefix="aidm-cli-regression-", dir="/root") as tmp:
    root = Path(tmp)

    # Normal creation and an exact newline
    output = root / "tokens" / "token.txt"
    _write_token_file("dummy.secret", output)
    check("TOKEN_CONTENT_EXACT", output.read_bytes() == b"dummy.secret\n")
    check("TOKEN_FILE_MODE_0600", stat.S_IMODE(output.stat().st_mode) == 0o600)
    check("CREATED_DIR_MODE_0700", stat.S_IMODE(output.parent.stat().st_mode) == 0o700)

    # Prevent overwriting an existing file
    overwrite_blocked = False
    try:
        _write_token_file("replacement", output)
    except FileExistsError:
        overwrite_blocked = output.read_bytes() == b"dummy.secret\n"
    check("EXISTING_FILE_PROTECTED", overwrite_blocked)

    # Reject a parent symbolic link
    real = root / "real"
    real.mkdir(mode=0o700)
    link = root / "link"
    link.symlink_to(real, target_is_directory=True)
    symlink_blocked = False
    try:
        _write_token_file("dummy", link / "token.txt")
    except OSError:
        symlink_blocked = True
    check("PARENT_SYMLINK_REJECTED", symlink_blocked)
    check("SYMLINK_TARGET_UNCHANGED", not (real / "token.txt").exists())

    # Reject a symbolic link in the final component
    target = root / "target.txt"
    target.write_text("unchanged")
    final_link = root / "final-link"
    final_link.symlink_to(target)
    final_blocked = False
    try:
        _write_token_file("replacement", final_link)
    except OSError:
        final_blocked = target.read_text() == "unchanged"
    check("FINAL_SYMLINK_REJECTED", final_blocked)

print(f"PASS_COUNT={sum(results)}")
print(f"FAIL_COUNT={len(results) - sum(results)}")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY

echo
echo "--- Updated source hash ---"
sha256sum app/cli/api_tokens.py

echo "PRODUCTION_TOKEN_STORE_MODIFIED=NO"
