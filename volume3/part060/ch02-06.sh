# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 60 — Chapter 2: Making the 422 Response a Fixed Message
# Section: 2.4 Fixing app/main.py
# Run on: VM 230
# Script 6 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: APPLY VALIDATION ERROR SANITIZER ====="

./venv/bin/python - <<'PY'
from pathlib import Path
import os
import stat
import tempfile

path = Path("/opt/ai-defense-manager/app/main.py")
original = path.read_text(encoding="utf-8")
before_stat = path.stat()

if "RequestValidationError" in original or "Invalid request" in original:
    raise SystemExit("ABORT: validation handler may already exist")

old_import = "from fastapi import FastAPI\n"
new_import = (
    "from fastapi import FastAPI, Request\n"
    "from fastapi.exceptions import RequestValidationError\n"
    "from fastapi.responses import JSONResponse\n"
)

if original.count(old_import) != 1:
    raise SystemExit("ABORT: unexpected FastAPI import layout")

updated = original.replace(old_import, new_import, 1)

anchor = "app.add_middleware(\n"
handler = (
    "@app.exception_handler(RequestValidationError)\n"
    "async def sanitized_validation_error(\n"
    "    request: Request,\n"
    "    exc: RequestValidationError,\n"
    "):\n"
    '    return JSONResponse(status_code=422, content={"detail": "Invalid request"})\n'
    "\n\n"
)

if updated.count(anchor) != 1:
    raise SystemExit("ABORT: middleware insertion point is not unique")

updated = updated.replace(anchor, handler + anchor, 1)

fd, temp_name = tempfile.mkstemp(
    prefix=".main.py.",
    suffix=".tmp",
    dir=str(path.parent),
)
try:
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())

    os.chown(temp_name, before_stat.st_uid, before_stat.st_gid)
    os.chmod(temp_name, stat.S_IMODE(before_stat.st_mode))
    os.replace(temp_name, path)

    dir_fd = os.open(path.parent, os.O_RDONLY | getattr(os, "O_DIRECTORY", 0))
    try:
        os.fsync(dir_fd)
    finally:
        os.close(dir_fd)
except BaseException:
    try:
        os.unlink(temp_name)
    except FileNotFoundError:
        pass
    raise

print("SOURCE_PATCHED=YES")
print("OWNER_AND_MODE_PRESERVED=YES")
PY

echo
echo "--- Python syntax check ---"
./venv/bin/python -m py_compile app/main.py
echo "PYTHON_SYNTAX=PASS"

echo
echo "--- Patch diff ---"
diff -u <(git show HEAD:app/main.py 2>/dev/null || true) app/main.py | head -100

echo
echo "--- Current source metadata and hash ---"
stat -c 'OWNER=%U:%G MODE=%a SIZE=%s' app/main.py
sha256sum app/main.py

echo
echo "SERVICE_RESTARTED=NO"
echo "PRODUCTION_DB_MODIFIED=NO"
echo "PRODUCTION_API_REQUESTS=NO"
