# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 1: Signer
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import tempfile

target = Path("app/services/firewall_authorization_signer.py")
source = target.read_text()
updated = source

old = "from datetime import datetime, timezone\n"
new = "from datetime import datetime, timezone\nfrom pathlib import Path\n"
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = "from app.services.analysis_history import _connection\n"
new = "from app.services.analysis_history import _connection, _connection_for_path\n"
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = "def _load_private_key() -> Ed25519PrivateKey:\n    path = settings.firewall_authorization_private_key_file\n"
new = (
    "def _load_private_key(private_key_path=None) -> Ed25519PrivateKey:\n"
    "    path = (\n"
    "        settings.firewall_authorization_private_key_file\n"
    "        if private_key_path is None\n"
    "        else str(private_key_path)\n"
    "    )\n"
)
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = (
    "    executor_id: str,\n"
    "    executor_principal_id: str,\n"
    ") -> dict:\n"
    '    """Atomically claim, sign, and persist one authorization token."""\n'
    "    private_key = _load_private_key()\n"
)
new = (
    "    executor_id: str,\n"
    "    executor_principal_id: str,\n"
    "    db_path: str | Path | None = None,\n"
    "    private_key_path: str | Path | None = None,\n"
    ") -> dict:\n"
    '    """Atomically claim, sign, and persist one authorization token."""\n'
    "    private_key = _load_private_key(private_key_path)\n"
)
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

old = "        with _connection() as conn:\n"
new = (
    "        connection_context = (\n"
    "            _connection()\n"
    "            if db_path is None\n"
    "            else _connection_for_path(Path(db_path))\n"
    "        )\n"
    "        with connection_context as conn:\n"
)
assert updated.count(old) == 1
updated = updated.replace(old, new, 1)

ast.parse(updated)
backup = target.with_name(target.name + ".bak-explicit-test-db-key")
assert not backup.exists(), f"Backup already exists: {backup}"
backup.write_text(source)
fd, temp_name = tempfile.mkstemp(prefix=target.name + ".", dir=str(target.parent))
try:
    with os.fdopen(fd, "w") as handle:
        handle.write(updated)
        handle.flush()
        os.fsync(handle.fileno())
    os.replace(temp_name, target)
finally:
    if os.path.exists(temp_name):
        os.unlink(temp_name)

print("BACKUP_CREATED", backup)
print("SIGNER_EXPLICIT_DB_AND_KEY_PATH_ADDED")
print("AST_PARSE_PASS")
PY
