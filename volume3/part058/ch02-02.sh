# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 2: Fixing How the Token File Is Written
# Section: 2.2 Testing a Safe Method with Temporary Code
# Run on: VM 230
# Script 2 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: SAFE TOKEN DIRECTORY WALK PROTOTYPE ====="

./venv/bin/python - <<'PY'
import os
import stat
import tempfile
from pathlib import Path

BASE_FLAGS = os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
FILE_FLAGS = os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW

def safe_write(token: str, output: Path):
    if not output.is_absolute() or ".." in output.parts:
        raise ValueError("Absolute path without '..' is required")

    parts = output.parts[1:]
    if not parts:
        raise ValueError("Output file path is required")

    fd = os.open("/", BASE_FLAGS)
    try:
        for component in parts[:-1]:
            try:
                next_fd = os.open(
                    component, BASE_FLAGS, dir_fd=fd
                )
            except FileNotFoundError:
                os.mkdir(component, 0o700, dir_fd=fd)
                next_fd = os.open(
                    component, BASE_FLAGS, dir_fd=fd
                )

            info = os.fstat(next_fd)
            if not stat.S_ISDIR(info.st_mode):
                os.close(next_fd)
                raise PermissionError("Path component is not a directory")
            if info.st_uid != 0 or stat.S_IMODE(info.st_mode) & 0o077:
                os.close(next_fd)
                raise PermissionError("Directory ownership or mode is unsafe")

            os.close(fd)
            fd = next_fd

        file_fd = os.open(
            parts[-1], FILE_FLAGS, 0o600, dir_fd=fd
        )
        try:
            os.fchmod(file_fd, 0o600)
            with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                file_fd = -1
                stream.write(token + "\n")
                stream.flush()
                os.fsync(stream.fileno())
        finally:
            if file_fd >= 0:
                os.close(file_fd)
        os.fsync(fd)
    finally:
        os.close(fd)

with tempfile.TemporaryDirectory(
    prefix="aidm-safe-walk-", dir="/root"
) as tmp:
    root = Path(tmp)
    results = []

    def check(name, condition):
        results.append(bool(condition))
        print(f"{name}={'PASS' if condition else 'FAIL'}")

    # Normal creation
    target = root / "a" / "b" / "token.txt"
    safe_write("dummy.secret", target)
    check("NORMAL_CREATE", target.read_text() == "dummy.secret\n")
    check("FILE_MODE_0600", stat.S_IMODE(target.stat().st_mode) == 0o600)
    check("DIR_MODE_0700", stat.S_IMODE(target.parent.stat().st_mode) == 0o700)

    # Parent symlink must be rejected
    real = root / "real"
    real.mkdir()
    link = root / "link"
    link.symlink_to(real, target_is_directory=True)
    rejected = False
    try:
        safe_write("dummy", link / "token.txt")
    except OSError:
        rejected = True
    check("PARENT_SYMLINK_REJECTED", rejected)
    check("LINK_TARGET_UNCHANGED", not (real / "token.txt").exists())

    # Existing final file must not be overwritten
    existing_rejected = False
    try:
        safe_write("replacement", target)
    except FileExistsError:
        existing_rejected = target.read_text() == "dummy.secret\n"
    check("EXISTING_FILE_PROTECTED", existing_rejected)

    # Parent directory permissions must not be changed
    shared = root / "shared"
    shared.mkdir(mode=0o700)
    os.chmod(shared, 0o700)
    before = stat.S_IMODE(shared.stat().st_mode)
    safe_write("dummy", shared / "another-token.txt")
    after = stat.S_IMODE(shared.stat().st_mode)
    check("EXISTING_DIR_MODE_UNCHANGED", before == after)

    print(f"PASS_COUNT={sum(results)}")
    print(f"FAIL_COUNT={len(results) - sum(results)}")

print("PRODUCTION_FILES_MODIFIED=NO")
print("PRODUCTION_DATABASE_ACCESSED=NO")
print("PRODUCTION_TOKEN_ISSUED=NO")
print("SERVICE_RESTARTED=NO")
PY
