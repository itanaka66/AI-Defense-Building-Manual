# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 3: Checking the Separation
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path

path = Path("tests/test_firewall_claim_transport.py")
source = path.read_text(encoding="utf-8")

old_import = "from unittest.mock import MagicMock, patch\n"
new_import = "from pathlib import Path\nfrom unittest.mock import MagicMock, Mock, patch\n"
assert source.count(old_import) == 1
source = source.replace(old_import, new_import, 1)

old = '''        @contextmanager
        def default_connection():
            yield sentinel

        with patch.object(
            transport, "_connection", default_connection
        ) as default, patch.object(
            transport, "_connection_for_path"
        ) as explicit:
'''
new = '''        default = Mock()

        @contextmanager
        def default_connection():
            default()
            yield sentinel

        with patch.object(
            transport, "_connection", default_connection
        ), patch.object(
            transport, "_connection_for_path"
        ) as explicit:
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-dbpath-isolation-fix")
temporary = path.with_name(path.name + ".tmp-dbpath-isolation-fix")
assert not backup.exists()
assert not temporary.exists()

backup.write_text(path.read_text(encoding="utf-8"), encoding="utf-8")
try:
    with temporary.open("x", encoding="utf-8") as stream:
        stream.write(source)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except Exception:
    temporary.unlink(missing_ok=True)
    raise

print("ISOLATION_TEST_FIX_PASS")
print("PATH_IMPORT_ADDED")
print("DEFAULT_CONNECTION_CALL_ASSERTION_FIXED")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
PY
