# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 58 — Chapter 2: Fixing How the Token File Is Written
# Section: 2.3 Integrating into the CLI
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: TOKEN CLI SAFE WRITER PATCH ====="

BACKUP_DIR="/var/backups/ai-defense-manager/token-cli-hardening-20261124"
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"

cp -a app/cli/api_tokens.py "$BACKUP_DIR/api_tokens.py.before"
sha256sum app/cli/api_tokens.py > "$BACKUP_DIR/SHA256.before"
chmod 600 "$BACKUP_DIR/api_tokens.py.before" "$BACKUP_DIR/SHA256.before"

./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/cli/api_tokens.py")
source = path.read_text()

start = source.index("def _write_token_file(")
end = source.index("\n\ndef main():", start)

replacement = '''def _write_token_file(token: str, output: Path) -> None:
    if not output.is_absolute() or ".." in output.parts:
        raise ValueError("Token output path must be absolute and normalized")

    parts = output.parts[1:]
    if not parts:
        raise ValueError("Token output file path is required")

    directory_fd = os.open(
        "/", os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW
    )

    try:
        for component in parts[:-1]:
            try:
                next_fd = os.open(
                    component,
                    os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW,
                    dir_fd=directory_fd,
                )
            except FileNotFoundError:
                os.mkdir(component, 0o700, dir_fd=directory_fd)
                next_fd = os.open(
                    component,
                    os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW,
                    dir_fd=directory_fd,
                )

            info = os.fstat(next_fd)
            if not stat.S_ISDIR(info.st_mode):
                os.close(next_fd)
                raise PermissionError("Token path component is not a directory")
            if info.st_uid != 0 or stat.S_IMODE(info.st_mode) & 0o077:
                os.close(next_fd)
                raise PermissionError(
                    "Token directory must be root-owned and inaccessible to group/others"
                )

            os.close(directory_fd)
            directory_fd = next_fd

        flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL | os.O_NOFOLLOW
        file_fd = os.open(
            parts[-1], flags, 0o600, dir_fd=directory_fd
        )

        try:
            os.fchmod(file_fd, 0o600)
            with os.fdopen(file_fd, "w", encoding="ascii") as stream:
                file_fd = -1
                stream.write(token + "\\\\n")
                stream.flush()
                os.fsync(stream.fileno())
        finally:
            if file_fd >= 0:
                os.close(file_fd)

        os.fsync(directory_fd)
    finally:
        os.close(directory_fd)
'''

path.write_text(source[:start] + replacement + source[end:])
print("SOURCE_PATCHED=YES")
PY

echo
echo "--- Syntax check ---"
./venv/bin/python -m py_compile app/cli/api_tokens.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- New source hash ---"
sha256sum app/cli/api_tokens.py

echo
echo "--- Backup verification ---"
sha256sum -c "$BACKUP_DIR/SHA256.before"

echo
echo "DATABASE_CHANGED=NO"
echo "TOKEN_ISSUED=NO"
echo "TOKEN_REVOKED=NO"
echo "SERVICE_RESTARTED=NO"
