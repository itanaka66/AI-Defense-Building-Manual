# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 2: Fixing How the Token File Is Written
# Section: 2.1 Testing the Current Method
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN FILE WRITER ISOLATED SECURITY TEST ====="

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path

from app.cli.api_tokens import _write_token_file

with tempfile.TemporaryDirectory(prefix="aidm-token-file-test-") as tmp:
    root = Path(tmp)
    results = []

    def check(name, condition):
        results.append(bool(condition))
        print(f"{name}={'PASS' if condition else 'FAIL'}")

    # 1. Normal creation
    normal_dir = root / "normal"
    normal_file = normal_dir / "token.txt"
    _write_token_file("dummy.token-secret", normal_file)

    mode = stat.S_IMODE(normal_file.stat().st_mode)
    dir_mode = stat.S_IMODE(normal_dir.stat().st_mode)

    check("NORMAL_FILE_CREATED", normal_file.is_file())
    check("NORMAL_FILE_MODE_0600", mode == 0o600)
    check("NORMAL_DIR_MODE_0700", dir_mode == 0o700)

    # 2. Existing file must not be overwritten
    existing_result = False
    try:
        _write_token_file("replacement", normal_file)
    except FileExistsError:
        existing_result = normal_file.read_text() == "dummy.token-secret\n"

    check("EXISTING_FILE_NOT_OVERWRITTEN", existing_result)

    # 3. Final-component symlink must not be followed
    target = root / "target.txt"
    target.write_text("unchanged")
    link = root / "linked-token.txt"
    link.symlink_to(target)

    symlink_result = False
    try:
        _write_token_file("replacement", link)
    except (FileExistsError, OSError):
        symlink_result = (
            link.is_symlink()
            and target.read_text() == "unchanged"
        )

    check("FINAL_SYMLINK_NOT_FOLLOWED", symlink_result)

    # 4. Parent-component symlink behavior (diagnostic)
    real_parent = root / "real-parent"
    real_parent.mkdir()
    linked_parent = root / "linked-parent"
    linked_parent.symlink_to(real_parent, target_is_directory=True)

    parent_result = "NOT_TESTED"
    try:
        _write_token_file("dummy", linked_parent / "token.txt")
        parent_result = "FOLLOWED"
    except Exception as exc:
        parent_result = type(exc).__name__

    print(f"PARENT_SYMLINK_BEHAVIOR={parent_result}")

    # 5. Directory outside root ownership is not tested by chown;
    # inspect current effective ownership only.
    print(f"TEST_PROCESS_EUID={os.geteuid()}")

    print(f"PASS_COUNT={sum(results)}")
    print(f"FAIL_COUNT={len(results) - sum(results)}")

print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("PRODUCTION_TOKEN_REVOKED=NO")
print("PRODUCTION_FILES_MODIFIED=NO")
print("SERVICE_RESTARTED=NO")
PY
