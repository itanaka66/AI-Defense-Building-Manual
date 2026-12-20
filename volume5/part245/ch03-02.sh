# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 245 — Chapter 3: Checking the Separation
# Run on: VM 230
# Script 2 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import os
from pathlib import Path
from unittest.mock import Mock

path = Path("tests/test_firewall_claim_transport.py")
source = path.read_text(encoding="utf-8")

old = '''        @contextmanager
        def explicit_connection(path):
            self.assertEqual(path, db_path)
            yield sentinel

        with patch.object(
            transport, "_connection"
        ) as default, patch.object(
            transport, "_connection_for_path", explicit_connection
        ) as explicit:
'''
new = '''        explicit = Mock()

        @contextmanager
        def explicit_connection(path):
            explicit(path)
            self.assertEqual(path, db_path)
            yield sentinel

        with patch.object(
            transport, "_connection"
        ) as default, patch.object(
            transport, "_connection_for_path", explicit_connection
        ):
'''
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-dbpath-explicit-fix")
temporary = path.with_name(path.name + ".tmp-dbpath-explicit-fix")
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

print("EXPLICIT_PATH_TEST_FIX_PASS")
print("AST_PARSE_PASS")
print(f"BACKUP={backup}")
PY
